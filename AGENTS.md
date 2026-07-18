# AGENTS.md

Instructions for AI agents (and useful for humans) working in this repository.

## The gate

`bundle exec rake` must stay green. It runs the minitest suite in `test/`
(`test/*_test.rb`), which stubs all HTTP with webmock — the tests never hit
the live Airtable API and must stay that way.

- Add or update tests for **every** behaviour change. A change without a test
  is not done.
- New HTTP interactions get webmock stubs, not live calls or VCR cassettes.

## Hard rules

1. **Zero runtime dependencies.** The gem uses only the standard library
   (`net/http`, `json`, `uri`, `openssl`, `delegate`). Do not add runtime
   gems to the gemspec — not for HTTP, not for instrumentation, not for
   anything. Development dependencies (test tooling) are fine.
2. **Never log or echo access tokens.** The token lives in the
   `Authorization` header only. Do not add it to log lines, error messages,
   inspect output, the `on_request` event hash, or exception payloads — and
   do not print one while debugging.
3. **`docs/api/` is extracted reference, not editable prose.** Those files
   are captured from airtable.com/developers/web/api with source URLs and
   retrieval dates in their headers. If a fact in them looks wrong or stale,
   re-fetch from airtable.com and regenerate the file — do not hand-edit API
   facts into them.

## Conventions

- **Commits:** one concern per commit. Imperative subject line; body explains
  *why* the change exists, not what the diff shows.
- **Code style:** match what's there — plain, explicit Ruby. No new
  metaprogramming beyond what already exists (`Record`'s dynamic accessors
  are the current ceiling). No DSLs, no monkey-patching, no `method_missing`
  in new code.
- **Errors:** raise `Airtable::Error`; keep type names aligned with the
  airtable.js mapping in `Airtable::Error::STATUS_CODE_ERROR_TYPES`.
- **Docs:** if you change public behaviour, update `README.md` and
  `docs/getting-started.md` in the same change; if you change internals in a
  way that invalidates `docs/architecture.md`, fix that too.

## Repository map

```
lib/
  airtable.rb              # requires + Airtable.escape_formula_value
  airtable/
    client.rb              # entry point; builds Table instances
    resource.rb            # HTTP machinery: connection, retries, backoff, request builders
    table.rb               # public API surface: read/write/batch/upsert
    record.rb              # record object, field key mapping
    record_set.rb          # one page of results + pagination offset
    error.rb               # Airtable::Error + status-code type mapping
    rate_limiter.rb        # process-global 5 req/s/base sliding window
    batch_result.rb        # successes/failures accumulator for batch calls
    configuration.rb       # logger + on_request hook
    version.rb
test/                      # minitest, webmock-stubbed; run via `bundle exec rake`
docs/
  getting-started.md       # newcomer guide
  architecture.md          # internals, rationale, thread-safety, known limits
  api/                     # extracted Airtable Web API reference (see hard rule 3)
airtable-rb.gemspec
llms.txt                   # curated doc index for LLM consumers
```

## Where the API contract lives

The gem is written against the Airtable Web API as captured in `docs/api/`
(14 files: auth, rate limits, errors, record CRUD, field model, metadata,
webhooks, attachment upload). When implementing or changing anything that
touches the wire format, check the relevant `docs/api/` file first; when the
live API has moved on, regenerate the reference file from airtable.com before
coding against the new behaviour.
