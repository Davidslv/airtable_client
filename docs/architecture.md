# Architecture

How the gem is put together, and why. Written for someone about to change the
code. Everything here describes the actual source in `lib/airtable_client/` — if the
code and this document disagree, the code wins and this document has a bug.

## Components

| Component | File | Role |
|---|---|---|
| `AirtableClient` | `lib/airtable_client.rb` | Entry point. Holds the access token and timeout; `client.table(base_id, name)` builds `Table` instances. Nothing else. |
| `AirtableClient::Resource` | `lib/airtable_client/resource.rb` | Base class for `Table`. Owns the HTTP machinery: persistent connection, request builders, retry loops, backoff, logging plumbing. |
| `AirtableClient::Table` | `lib/airtable_client/table.rb` | The API surface: `records`/`select`/`all`/`find`, `create`/`update`/`update_record_fields`/`destroy`, the batch methods, `upsert`. Also response parsing, error checking, and per-request logging. |
| `AirtableClient::Record` | `lib/airtable_client/record.rb` | A record: field storage with underscored-symbol keys, `[]`/`[]=`, dynamic accessors, `fields` (original column names, for request bodies), `fields_for_update` (same minus `id`). |
| `AirtableClient::RecordSet` | `lib/airtable_client/record_set.rb` | One page of results. `SimpleDelegator` around the records array, plus the pagination `offset`. |
| `AirtableClient::Error` | `lib/airtable_client/error.rb` | The one exception class. Carries `message`, `type`, `status_code`; maps status codes to airtable.js-style type names. |
| `AirtableClient::RateLimiter` | `lib/airtable_client/rate_limiter.rb` | Process-global singleton. Sliding-window limiter, 5 req/s per base, keyed by base ID. Thread-safe. |
| `AirtableClient::BatchResult` | `lib/airtable_client/batch_result.rb` | Accumulator for batch calls: `successes`, `failures` (record + error pairs), `created_record_ids`, `all_succeeded?`. |
| `AirtableClient::Configuration` | `lib/airtable_client/configuration.rb` | Global config: `logger` and the `on_request` instrumentation callback. |

Relationships: `AirtableClient` creates `Table`; `Table < Resource`. `Table` methods
return `Record`, `RecordSet`, or `BatchResult`, and raise `Error`. `Resource`
consults the `RateLimiter` singleton and `AirtableClient.configuration` on every
request.

## The request pipeline

Every API call flows through `Resource#perform_request`:

1. **Rate-limiter wait.** `RateLimiter.instance.wait!(app_token)` blocks until
   a slot is free in the 5-requests-per-second sliding window for that base.
   This happens before *every* attempt, including retries.
2. **Persistent connection, reconnect-once.** The request runs over the
   Table's cached `Net::HTTP` connection (`keep_alive_timeout` 30s). If the
   socket has died (`IOError`, `ECONNRESET`, `EPIPE`, `OpenSSL::SSL::SSLError`),
   the connection is closed, rebuilt, and the request retried exactly once
   (`perform_request_with_connection_retry`). A second failure propagates.
3. **429/503 retry loop.** If the response status is 429 or 503, the request
   is retried up to `MAX_API_RETRIES` (3) total attempts, sleeping
   `backoff_delay(attempt)` between tries: `2^(attempt-1)` seconds base plus
   full jitter (`base + rand * base`), so attempt 1 waits 1–2s, attempt 2
   waits 2–4s. Timing (`duration_ms`) and body sizes are captured per attempt.
4. **Parse.** `Table#parse_response` JSON-parses the body; an empty body
   becomes `{}`; unparseable bodies raise `Error.from_response` immediately.
5. **Error classification.** `Table#check_and_raise_error` raises
   `AirtableClient::Error` when the parsed body contains an `error` hash (keeping
   Airtable's specific `type` if present, otherwise classifying by status
   code), and also on any >= 400 status that carried no error hash. Batch
   methods differ: they *catch* per-chunk errors into the `BatchResult`
   instead of letting one chunk's failure abort the rest.
6. **Logging / instrumentation.** `Table#log_response` emits one info line
   per request (`[Airtable] 200 GET Contacts 41ms request=0b response=1234b`)
   and invokes `AirtableClient.configuration.on_request` with the structured event
   hash. This runs before error raising, so failed requests are observed too.

## Design rationale

**Why a persistent connection per Table.** TLS handshakes to
`api.airtable.com` dominate the cost of small requests. A `Table` is the
natural unit of "a stream of requests to the same host", so it owns one
started `Net::HTTP` connection and reuses it, rebuilding lazily only when the
socket is found dead. The alternative — a shared connection pool — would drag
in a dependency or a lot of code for a gem whose typical caller is a job
touching one or two tables.

**Why the rate limiter is process-global and keyed by base.** Airtable
enforces 5 req/s *per base*, not per client object or per table. Callers
routinely build many short-lived `Table` instances (and multiple threads in a
job processor) that all hit the same base; a per-Table limiter would let them
collectively exceed the limit. A singleton keyed by `app_token` makes all
tables and threads in the process share one budget per base, which matches
what Airtable actually meters. Server-side 429s still get the retry loop as a
backstop.

**Why errors mirror airtable.js type names.** `STATUS_CODE_ERROR_TYPES`
(`AUTHENTICATION_REQUIRED`, `NOT_AUTHORIZED`, `NOT_FOUND`, `INVALID_REQUEST`,
...) matches the official JavaScript client's error handler. Airtable's own
error bodies use these type strings, teams often run both clients, and
matching the reference client means one vocabulary for alerting and rescue
logic. A type from the response body always wins over the status-code
fallback, because Airtable's specific types (`UNKNOWN_COLUMN_NAME`) are more
informative.

**Why zero runtime dependencies.** Everything is stdlib: `net/http`, `json`,
`uri`, `openssl`, `delegate`. A thin API client is exactly the kind of gem
that ends up in large bundles, where every transitive dependency is a version
conflict and an audit surface. Nothing this gem does needs more than stdlib,
so it takes nothing more. This is a hard rule for contributions.

**Why instrumentation is a callback, not a dependency.** The `on_request`
hook hands you a plain hash per request and lets *you* decide what NewRelic,
StatsD, or OpenTelemetry call to make. Baking in any one vendor would violate
the zero-dependency rule and pick a winner the gem has no business picking.
Same logic for `logger`: any duck-typed logger works, and with none
configured the gem degrades to `$stderr` for info/warn and silence for debug.

## Thread-safety contract

- **`Table` instances are NOT thread-safe.** Each holds one `Net::HTTP`
  connection plus mutable per-request state (`@last_request_duration_ms`
  etc.). Give each thread its own `Table` — they are cheap to build.
- **`RateLimiter` IS thread-safe.** The singleton is created under a mutex,
  buckets are created under a mutex, and each bucket's window is
  mutex-guarded — with the important detail that the mutex is *released*
  while sleeping, so one waiting thread doesn't block others from taking a
  freed slot.
- `Configuration` is plain attribute writes; set it once at boot, before
  spawning threads.

## Where this design would strain

Honest limits — none are bugs, all are trade-offs that fit the current scale:

- **Multi-process deployments defeat the rate limiter.** The limiter is
  process-local. Five Puma workers or Sidekiq processes each believe they
  have 5 req/s to a base, for 25 req/s in aggregate. The 429 retry loop
  absorbs the overflow, but a cross-process budget would need shared state
  (e.g. Redis) — which the zero-dependency rule currently rules out of core.
- **One connection per Table means many Tables = many sockets.** Code that
  builds hundreds of long-lived `Table` objects holds hundreds of open TLS
  connections. Fine for the typical handful; a connection pool would be the
  fix if that pattern emerges.
- **The retry loop sleeps in-thread.** Backoff (`Kernel.sleep`) and
  rate-limit waits block the calling thread. In a threaded job processor
  that's a worker doing nothing for up to several seconds. There is no async
  or fiber-aware path.
- **Batch chunk size is a process-global setting.** `AirtableClient.configuration.batch_size`
  (default 10, Airtable's long-documented per-request cap) applies to every
  table in the process; there is no per-table or per-call override.
- **The base URI is hardcoded.** `Resource::BASE_URI` is
  `https://api.airtable.com`. The attachment-upload endpoint lives on
  `content.airtable.com` (see `docs/api/14-upload-attachment.md`), so
  supporting uploads would need per-request host plumbing, not just a new
  method.
- **`Record`'s accessors are defined at the class level.** `define_accessor`
  does `self.class.send(:define_method, ...)`, so field-name methods are
  shared across *all* `Record` instances in the process. Reading a field one
  record doesn't have returns `nil` via the shared method rather than raising
  `NoMethodError`, and the method table grows monotonically with every
  distinct field name ever seen.
- **Rate-limiter buckets are never evicted.** One bucket per base ID, kept
  forever. Trivial for a handful of bases; a process that touches thousands
  of distinct bases would want LRU eviction (noted in the source).
