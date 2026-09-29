require 'test_helper'
require 'logger'

describe AirtableClient::Configuration do
  before do
    AirtableClient.reset_configuration!
    @table = AirtableClient.new("api_key").table("appkey", "Test Table")
  end

  after do
    AirtableClient.reset_configuration!
  end

  it "routes log lines to a configured logger instead of $stderr" do
    log_output = StringIO.new
    AirtableClient.configure { |config| config.logger = Logger.new(log_output) }

    stub_airtable_response! "https://api.airtable.com/v0/appkey/Test%20Table",
      { "records" => [] }

    stderr_output = StringIO.new
    original_stderr = $stderr
    $stderr = stderr_output
    begin
      @table.records
    ensure
      $stderr = original_stderr
    end

    assert_includes log_output.string, '[Airtable] 200 GET Test Table'
    assert_empty stderr_output.string
  end

  it "falls back to $stderr when no logger is configured" do
    stub_airtable_response! "https://api.airtable.com/v0/appkey/Test%20Table",
      { "records" => [] }

    stderr_output = StringIO.new
    original_stderr = $stderr
    $stderr = stderr_output
    begin
      @table.records
    ensure
      $stderr = original_stderr
    end

    assert_includes stderr_output.string, '[Airtable] 200 GET Test Table'
  end

  it "defaults batch_size to 10" do
    assert_equal 10, AirtableClient.configuration.batch_size
  end

  it "rejects a non-positive or non-integer batch_size" do
    assert_raises(ArgumentError) { AirtableClient.configuration.batch_size = 0 }
    assert_raises(ArgumentError) { AirtableClient.configuration.batch_size = -1 }
    assert_raises(ArgumentError) { AirtableClient.configuration.batch_size = "5" }
    assert_raises(ArgumentError) { AirtableClient.configuration.batch_size = 2.5 }
  end

  it "chunks batch operations by the configured batch_size" do
    AirtableClient.configure { |config| config.batch_size = 2 }

    stub_airtable_response! "https://api.airtable.com/v0/appkey/Test%20Table",
      { "records" => [] }, :post

    records = 5.times.map { |i| AirtableClient::Record.new(name: "Record #{i}") }
    capture_io { @table.create_batch(records) }

    assert_requested(:post, "https://api.airtable.com/v0/appkey/Test%20Table", times: 3)
  end

  it "invokes on_request with the request event" do
    events = []
    AirtableClient.configure { |config| config.on_request = ->(event) { events << event } }

    stub_airtable_response! "https://api.airtable.com/v0/appkey/Test%20Table",
      { "records" => [] }

    capture_io { @table.records }

    assert_equal 1, events.length
    event = events.first
    assert_equal 200, event[:status_code]
    assert_equal 'Test Table', event[:table]
    assert_equal 'GET', event[:http_method]
    assert_nil event[:error_type]
    assert_kind_of Integer, event[:duration_ms]
  end

  it "includes error details in the on_request event" do
    events = []
    AirtableClient.configure { |config| config.on_request = ->(event) { events << event } }

    stub_airtable_response! "https://api.airtable.com/v0/appkey/Test%20Table",
      { "error" => { "type" => "NOT_FOUND", "message" => "Route not found" } }, :get, 404

    capture_io do
      assert_raises(AirtableClient::Error) { @table.records }
    end

    assert_equal 'NOT_FOUND', events.first[:error_type]
    assert_equal 'Route not found', events.first[:error_message]
    assert_equal 404, events.first[:status_code]
  end
end
