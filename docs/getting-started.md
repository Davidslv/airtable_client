# Getting started

This guide takes you from nothing to reading and writing Airtable records. Every
example uses the real method signatures from the source — if something here
doesn't work, that's a bug worth reporting.

## Install

`airtable_client` is not published to RubyGems yet. In a Gemfile:

```ruby
gem 'airtable_client', git: 'https://github.com/Davidslv/airtable_client'
```

Moving from the old `airtable` gem? See the migration table in the
[README](../README.md#moving-from-the-airtable-gem).

Then:

```ruby
require 'airtable_client'
```

The gem has zero runtime dependencies and supports Ruby 3.1 and later.

## Get a personal access token

The gem authenticates with an Airtable personal access token (the old
user-wide API keys are deprecated by Airtable).

1. Go to <https://airtable.com/create/tokens>.
2. Create a token with the scopes you need — `data.records:read` to read
   records, `data.records:write` to create, update, or delete them.
3. Grant the token access to the base(s) you want to work with.

Keep the token out of source control. Load it from the environment:

```ruby
token = ENV.fetch('AIRTABLE_ACCESS_TOKEN')
```

## First client and table

```ruby
client = AirtableClient.new(token)
table  = client.table('appXXXXXXXXXXXXXX', 'Contacts')
```

The first argument to `table` is the base ID (starts with `app`, visible in
the base URL or the API docs for your base); the second is the table name as
it appears in Airtable.

`Client.new` accepts an optional `timeout:` keyword (seconds, default 52)
applied to connection open, read, and write:

```ruby
client = AirtableClient.new(token, timeout: 10)
```

A `Table` holds its own persistent HTTP connection. Reuse one table object
for many calls; do not share one instance across threads (see
[architecture.md](architecture.md) for the thread-safety contract).

## Reading records

### One page: `records`

```ruby
page = table.records(limit: 50, sort: ['Name', :asc])
page.records  # => [AirtableClient::Record, ...]
page.offset   # => "itrXXX..." pagination token, or nil on the last page

next_page = table.records(limit: 50, offset: page.offset)
```

`records` returns an `AirtableClient::RecordSet`, which delegates to its array of
records — you can call `each`, `map`, `first`, and so on directly on it.
Supported options: `limit:`, `offset:`, `sort: [field, direction]`,
`fields: [...]`, `view:`.

### Everything: `all`

```ruby
contacts = table.all                      # follows offsets until done
contacts = table.all(sort: ['Name', :desc])
```

`all` returns a plain array of `AirtableClient::Record` objects.

### Filtered queries: `select`

```ruby
results = table.select(
  formula: 'AND({Status} = \'Active\', {Count} > 5)',
  fields:  ['Name', 'Email'],
  view:    'Main View',
  sort:    ['Name', 'asc'],
  limit:   10
)
```

`select` maps `limit:` to the API's `maxRecords` and `formula:` to
`filterByFormula`. The formula must be a `String` — anything else raises
`ArgumentError`.

### One record: `find`

```ruby
record = table.find('recXXXXXXXXXXXXXX')
record.id       # => "recXXXXXXXXXXXXXX"
record['Name']  # original column name
record.name     # underscored accessor for the same field
```

### Escaping user input in formulas

Never interpolate raw user input into a formula. Use
`AirtableClient.escape_formula_value`, which escapes backslashes and single quotes
and wraps the value in single quotes:

```ruby
formula = "{Email} = #{AirtableClient.escape_formula_value(params[:email])}"
table.select(formula: formula)
```

## Writing records

### Create

```ruby
record = AirtableClient::Record.new('Name' => 'Ada Lovelace', 'Email' => 'ada@example.com')
table.create(record)
record.id  # populated from the API response
```

`create` mutates the record you pass in (assigning the new `id` and any
computed fields) and returns it.

### Update (full replace)

```ruby
record = table.find('recXXXXXXXXXXXXXX')
record['Name'] = 'Ada King'
table.update(record)
```

`update` issues a `PUT` — Airtable replaces the record's fields with what you
send. Fields you don't include are cleared.

### Update specific fields (partial)

```ruby
updated = table.update_record_fields('recXXXXXXXXXXXXXX', 'Name' => 'Ada King')
```

`update_record_fields` issues a `PATCH` — only the named fields change. It
returns a new `AirtableClient::Record` built from the response.

### Destroy

```ruby
table.destroy('recXXXXXXXXXXXXXX')
```

## Batch operations

The batch methods chunk requests automatically — `AirtableClient.configuration.batch_size`
records per request (default 10, Airtable's long-documented per-request
maximum) — so you can pass any number of records. Each
returns an `AirtableClient::BatchResult` rather than raising on partial failure —
one bad chunk doesn't lose the rest.

```ruby
records = names.map { |n| AirtableClient::Record.new('Name' => n) }
result  = table.create_batch(records)

result.all_succeeded?  # => true / false
result.successes       # => [AirtableClient::Record, ...] created records
result.failures        # => [{ record: <input>, error: AirtableClient::Error }, ...]
```

```ruby
# Each record must have an id; sent as PATCH (partial update).
table.update_batch(records)

# Takes record ID strings, not Record objects.
table.destroy_batch(['recAAA...', 'recBBB...'])
```

## Upsert

Find-or-create in one call, keyed on the field(s) you choose:

```ruby
records = [AirtableClient::Record.new('Email' => 'ada@example.com', 'Name' => 'Ada')]
result  = table.upsert(records, fields_to_merge_on: ['Email'])

result.successes           # all records, created or updated
result.created_record_ids  # IDs of records that were newly created
result.failures            # per-record failures, as with the other batch methods
```

## Configuration

Optional, global:

```ruby
AirtableClient.configure do |config|
  config.logger     = Rails.logger
  config.on_request = ->(event) { StatsD.increment('airtable.request', tags: event) }
end
```

- `logger` — any object responding to `debug`/`info`/`warn`. Without one,
  info and warn lines go to `$stderr` and debug lines (connection lifecycle)
  are suppressed.
- `on_request` — a callable invoked after every API response with an event
  hash: `{ status_code:, table:, http_method:, duration_ms:,
  request_body_size:, response_body_size:, error_type:, error_message: }`.
  Wire it to whatever metrics system you use; the gem never depends on one.

## Errors, retries, rate limiting

You mostly don't have to think about these:

- The gem rate-limits itself client-side to Airtable's 5 requests/second/base,
  so bursts queue instead of triggering 429s.
- 429 and 503 responses are retried automatically (up to 3 attempts, with
  exponential backoff and jitter).
- Everything else raises `AirtableClient::Error`, which carries `message`, `type`
  (Airtable's error type, e.g. `UNKNOWN_COLUMN_NAME`, or a status-code-derived
  type like `NOT_AUTHORIZED`), and `status_code`.

```ruby
begin
  table.create(record)
rescue AirtableClient::Error => e
  e.type         # => "INVALID_REQUEST"
  e.status_code  # => 422
  e.message
end
```

For how all of this fits together internally, read
[architecture.md](architecture.md).
