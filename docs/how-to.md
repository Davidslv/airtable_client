# How-to recipes

Task-oriented recipes for things the [getting started guide](getting-started.md)
doesn't cover. Each one is grounded in the gem's actual source and test suite.

- [Using the gem in Rails and Sidekiq](#using-the-gem-in-rails-and-sidekiq)
- [Testing your application against airtable_client](#testing-your-application-against-airtable_client)
- [Paginating large tables](#paginating-large-tables)
- [Handling partial batch failures](#handling-partial-batch-failures)

## Using the gem in Rails and Sidekiq

### Configuration goes in an initializer

`AirtableClient.configure` sets process-global state, so run it once at boot:

```ruby
# config/initializers/airtable.rb
AirtableClient.configure do |config|
  config.logger = Rails.logger

  # Optional: wire request metrics to whatever you use. The event hash is
  # { status_code:, table:, http_method:, duration_ms:, request_body_size:,
  #   response_body_size:, error_type:, error_message: }
  config.on_request = lambda do |event|
    StatsD.increment(
      'airtable.request',
      tags: ["status:#{event[:status_code]}", "table:#{event[:table]}"]
    )
    StatsD.histogram('airtable.request.duration_ms', event[:duration_ms])
  end
end
```

With `logger` set, the gem's per-request info lines and retry warnings go
through `Rails.logger` instead of `$stderr`, and connection lifecycle events
appear at debug level.

### Reading the token

Load the personal access token from Rails credentials or the environment —
never hard-code it:

```ruby
token = Rails.application.credentials.dig(:airtable, :access_token) ||
        ENV.fetch('AIRTABLE_ACCESS_TOKEN')
```

### Thread safety in practice

The rules follow directly from the gem's design:

**Build a fresh `Table` per job or request.** A `Table` owns a persistent
HTTP connection and is *not* thread-safe. Constructing one is cheap — the
connection only opens on the first actual request — so there is no
performance reason to share instances:

```ruby
class SyncContactJob
  include Sidekiq::Job

  def perform(record_id, fields)
    table = AirtableClient.new(token).table('appXXXXXXXXXXXXXX', 'Contacts')
    table.update_record_fields(record_id, fields)
  end

  private

  def token
    Rails.application.credentials.dig(:airtable, :access_token)
  end
end
```

**Never memoize a `Table` in class-level state shared across threads:**

```ruby
# BAD — one connection shared by every Sidekiq thread
CONTACTS = AirtableClient.new(token).table('appXXX', 'Contacts')

# BAD for the same reason
def self.table
  @table ||= AirtableClient.new(token).table('appXXX', 'Contacts')
end
```

Sidekiq runs jobs on many threads in one process; a shared `Net::HTTP`
connection will corrupt in-flight requests.

**The rate limiter is already shared — don't add your own.**
`AirtableClient::RateLimiter` is a process-global, thread-safe singleton keyed by
base ID. Ten concurrent jobs hitting the same base collectively respect
Airtable's 5 requests/second/base limit; you don't need to serialise jobs
yourself.

**Size Sidekiq concurrency with the sleeps in mind.** Rate-limiter waits,
429/503 retry backoff (up to two retries with exponential backoff and
jitter), and the request-per-chunk cadence of batch operations all block the
calling worker thread with plain `sleep`. A queue full of large batch jobs
against one base will keep threads occupied mostly waiting — consider a
dedicated low-concurrency queue for heavy Airtable work rather than letting
it starve your default queue.

## Testing your application against airtable_client

The gem's own suite tests through [WebMock](https://github.com/bblimke/webmock),
and your application tests can use exactly the same patterns. The gem talks
plain `Net::HTTP`, which WebMock intercepts out of the box.

### The URL shape

Every request goes to:

```
https://api.airtable.com/v0/BASE_ID/TABLE_NAME
```

with the table name URL-encoded — `"Test Table"` becomes `Test%20Table`.
Single-record operations append `/RECORD_ID`.

### Stubbing reads, writes, and errors

These patterns are lifted from the gem's `test/` directory
(`test_helper.rb`, `configuration_test.rb`, `batch_test.rb`):

```ruby
base_url = 'https://api.airtable.com/v0/appXXV84Qu/Test%20Table'

# List records (GET)
stub_request(:get, base_url)
  .to_return(
    body: { 'records' => [{ 'id' => 'rec1', 'fields' => { 'Name' => 'Ada' } }] }.to_json,
    status: 200,
    headers: { 'Content-Type' => 'application/json' }
  )

# Create (POST) — echo back a record with an id
stub_request(:post, base_url)
  .to_return(
    body: { 'records' => [{ 'id' => 'rec1', 'fields' => { 'Name' => 'Ada' } }] }.to_json,
    status: 200,
    headers: { 'Content-Type' => 'application/json' }
  )

# Partial update (PATCH) on a single record
stub_request(:patch, "#{base_url}/rec1")
  .to_return(
    body: { 'id' => 'rec1', 'fields' => { 'Name' => 'Ada King' } }.to_json,
    status: 200,
    headers: { 'Content-Type' => 'application/json' }
  )

# An API error — the body shape Airtable actually returns
stub_request(:get, base_url)
  .to_return(
    body: { 'error' => { 'type' => 'NOT_FOUND', 'message' => 'Route not found' } }.to_json,
    status: 404,
    headers: { 'Content-Type' => 'application/json' }
  )
```

With the error stub in place, the gem raises `AirtableClient::Error` and your test
can assert on `e.type` and `e.status_code`.

### Asserting request counts

Useful for verifying batch chunking — the gem sends
`AirtableClient.configuration.batch_size` records per request (default 10), so 15
records means 2 requests:

```ruby
records = 15.times.map { |i| AirtableClient::Record.new('Name' => "Record #{i}") }
table.create_batch(records)

assert_requested(:post, base_url, times: 2)
```

### Keep the rate limiter out of your tests

The client-side rate limiter is real — five stubbed requests in a tight loop
will genuinely sleep. Do what the gem's own batch tests do: swap in a
generous limiter and reset it afterwards.

```ruby
before do
  AirtableClient::RateLimiter.instance =
    AirtableClient::RateLimiter.new(max_requests: 1000, window_seconds: 1.0)
end

after do
  AirtableClient::RateLimiter.reset!
end
```

### Don't try to test the gem's retry behaviour

It's tempting to stub a 429 followed by a 200 and assert your code survives.
It works — but the backoff `sleep` between attempts is internal to the gem,
with no seam to disable it from outside, so the test really sleeps for
seconds. Retry behaviour is the gem's responsibility and is covered by the
gem's own suite; test your application logic against clean success and error
stubs instead.

### Never use a real token

Stubs match regardless of the `Authorization` header, so any placeholder
string works:

```ruby
table = AirtableClient.new('test-token').table('appXXV84Qu', 'Test Table')
```

A real personal access token in test code is a credential leak waiting to be
committed — and if WebMock is ever misconfigured, a test that silently
mutates production data.

## Paginating large tables

### `all` — simple, but everything in memory

```ruby
contacts = table.all
```

`all` loops through offsets internally and returns one plain array. That
means **every record is held in memory at once** — fine for hundreds or a
few thousand records, a problem for very large tables or memory-constrained
workers.

### Manual pagination with `records` and `offset`

`records` returns an `AirtableClient::RecordSet` carrying an `offset` token for
the next page (`nil` on the last page). Loop, process, and discard each page:

```ruby
offset = nil
loop do
  page = table.records(limit: 100, offset: offset)
  page.records.each { |record| process(record) }

  offset = page.offset
  break if offset.nil? || offset.empty?
end
```

Each page can be garbage-collected once processed, so peak memory stays at
one page (at most 100 records) no matter how big the table is. The
process-global rate limiter paces the page requests automatically.

### Better: don't fetch what you don't need

Before paginating everything, ask whether `select` can bound the result set
server-side:

```ruby
# Cap the total records returned (maps to the API's maxRecords)
recent = table.select(limit: 200, sort: ['Created', :desc])

# Filter server-side rather than fetching all and filtering in Ruby
active = table.select(
  formula: "{Status} = 'Active'",
  fields:  ['Name', 'Email']   # only pull the columns you use
)
```

`limit:` in `select` maps to `maxRecords`, `formula:` to `filterByFormula`,
and `fields:` trims each record's payload. A bounded, filtered query is
almost always cheaper than paginating the whole table — fewer requests,
less rate-limiter waiting, less memory.

## Handling partial batch failures

### BatchResult anatomy

`create_batch`, `update_batch`, `destroy_batch`, and `upsert` never raise on
partial failure. They return an `AirtableClient::BatchResult`:

```ruby
result = table.create_batch(records)

result.all_succeeded?      # => true when failures is empty
result.successes           # => [AirtableClient::Record, ...] from the API responses
result.failures            # => [{ record: <input>, error: AirtableClient::Error }, ...]
result.created_record_ids  # => populated by upsert: IDs of newly created records
```

Each failure hash pairs the **input you passed** (`record:` — a `Record`
object, or a record ID string for `destroy_batch`) with the
`AirtableClient::Error` that felled it, so you always know exactly what to
re-submit.

One important property: records are sent in chunks of
`AirtableClient.configuration.batch_size` (default 10), and an API error marks the
**whole chunk** as failed — Airtable rejects the request, not individual
rows. The upside is that retrying `failures` re-sends at most chunk-sized
groups, never the records that already succeeded.

### A bounded retry pattern

Inspect each failure's error and re-submit only what's worth retrying.
Validation errors (`INVALID_REQUEST`, 422) will fail identically every time;
server-side trouble might not. Note the gem has *already* retried 429 and
503 internally before a failure reaches the `BatchResult`, so this is a
second, coarser-grained layer for persistent flakiness:

```ruby
RETRYABLE_STATUSES = [429, 500, 503].freeze
MAX_ATTEMPTS = 3

def retryable?(error)
  RETRYABLE_STATUSES.include?(error.status_code) || error.type == 'SERVER_ERROR'
end

successes = []
permanent_failures = []
pending = records

MAX_ATTEMPTS.times do
  result = table.create_batch(pending)
  successes.concat(result.successes)

  retryable, permanent = result.failures.partition { |f| retryable?(f[:error]) }
  permanent_failures.concat(permanent)
  pending = retryable.map { |f| f[:record] }
  break if pending.empty?

  sleep 2  # give the API a moment; this blocks the current thread
end

# Anything still pending exhausted its attempts
permanent_failures.each do |failure|
  logger.error(
    "Airtable create failed: #{failure[:error].type} " \
    "(#{failure[:error].status_code}) #{failure[:error].message}"
  )
end
raise "#{pending.size} records unresolved after #{MAX_ATTEMPTS} attempts" if pending.any?
```

The same shape works for `update_batch` and `destroy_batch` (for the latter,
`f[:record]` is the record ID string, so `pending` feeds straight back in).

One caveat for `create_batch` specifically: because a chunk fails as a unit,
retrying is safe from duplicates — a rejected chunk created nothing. But if
your job itself can be re-run from the top (Sidekiq retries, for instance),
consider `upsert` with `fields_to_merge_on:` keyed on a unique field instead
of `create_batch`; it makes the whole operation idempotent.
