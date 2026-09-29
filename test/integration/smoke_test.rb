# Live smoke test — talks to the REAL Airtable API. Run via `bundle exec
# rake smoke`, never as part of the default suite (which is offline and
# WebMock-backed; this file deliberately does not load test_helper).
#
# Requires a dedicated throwaway base:
#   AIRTABLE_SMOKE_TOKEN    personal access token scoped to that base only
#                           (data.records:read + data.records:write)
#   AIRTABLE_SMOKE_BASE_ID  the base id (appXXXXXXXXXXXXXX)
#   AIRTABLE_SMOKE_TABLE    table name, default 'Smoke' — needs a
#                           single-line-text field called 'Name'
#
# Skips cleanly when the environment variables are absent. Deletes every
# record it creates, including on failure.

require 'airtable_client'
require 'minitest/autorun'
require 'minitest/spec'

describe 'live Airtable API smoke' do
  before do
    @token = ENV['AIRTABLE_SMOKE_TOKEN']
    @base_id = ENV['AIRTABLE_SMOKE_BASE_ID']
    skip 'AIRTABLE_SMOKE_TOKEN / AIRTABLE_SMOKE_BASE_ID not set — skipping live smoke' if @token.nil? || @token.empty? || @base_id.nil? || @base_id.empty?

    table_name = ENV['AIRTABLE_SMOKE_TABLE']
    table_name = 'Smoke' if table_name.nil? || table_name.empty?
    @table = AirtableClient.new(@token).table(@base_id, table_name)
    @run_marker = "smoke-#{Process.pid}-#{Time.now.to_i}"
    @created_ids = []
  end

  after do
    next if @created_ids.empty?

    begin
      @table.destroy_batch(@created_ids)
    rescue AirtableClient::Error
      # best-effort cleanup; leftovers carry the run marker in Name
    end
  end

  it 'round-trips records against the real API' do
    # create → find
    record = @table.create(AirtableClient::Record.new('Name' => "#{@run_marker}-single"))
    @created_ids << record.id
    refute_nil record.id, 'create should assign an id'
    found = @table.find(record.id)
    assert_equal "#{@run_marker}-single", found[:name]

    # partial update (PATCH)
    updated = @table.update_record_fields(record.id, 'Name' => "#{@run_marker}-updated")
    assert_equal "#{@run_marker}-updated", updated[:name]

    # batch create across more than one chunk (12 records, default batch_size 10)
    batch = (1..12).map { |i| AirtableClient::Record.new('Name' => "#{@run_marker}-batch-#{i}") }
    result = @table.create_batch(batch)
    @created_ids.concat(result.successes.map(&:id))
    assert_equal 12, result.successes.length, "batch failures: #{result.failures.inspect}"

    # upsert: one match (update), one miss (create)
    upserted = @table.upsert(
      [
        AirtableClient::Record.new('Name' => "#{@run_marker}-batch-1"),
        AirtableClient::Record.new('Name' => "#{@run_marker}-upsert-new")
      ],
      fields_to_merge_on: ['Name']
    )
    @created_ids.concat(upserted.created_record_ids)
    assert_equal 1, upserted.created_record_ids.length, 'exactly one upsert record should be newly created'

    # error classification on a missing record
    error = assert_raises(AirtableClient::Error) { @table.find('recDoesNotExist12345') }
    assert_equal 404, error.status_code
    refute_nil error.type

    # cleanup happens in after; verify batch delete works while we're here
    delete_result = @table.destroy_batch(@created_ids)
    assert delete_result.failures.empty?, "delete failures: #{delete_result.failures.inspect}"
    @created_ids.clear
  end
end
