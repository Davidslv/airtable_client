# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-09-30

First release under the `airtable_client` name. This gem is a fork of
[nesquena/airtable-ruby](https://github.com/nesquena/airtable-ruby), heavily
reworked.

### Added

- Contract-drift watch: `tools/extract_api_contract.rb` snapshots Airtable's
  published OpenAPI contract into `docs/api/.contract/`, and a weekly
  workflow opens an `api-drift` issue when the live contract diverges.
- Credential-gated live smoke suite (`bundle exec rake smoke`) exercising a
  real record round-trip; runs weekly once the smoke secrets are configured
  and skips cleanly until then.
- Client-side thread-safe sliding-window rate limiter: 5 requests per second
  per base.
- Automatic retry on HTTP 429 and 503 with exponential backoff and full jitter
  (maximum 3 attempts).
- Automatic reconnect on dropped connections.
- Error classification via `AirtableClient::Error`, exposing `type` and
  `status_code`, with type names matching airtable.js status-code types.
- Batch create, update, and delete with automatic chunking (configurable
  via `batch_size`, default 10) and
  `BatchResult` partial-failure reporting.
- Upsert support via `performUpsert`.
- Formula-value escaping helper: `AirtableClient.escape_formula_value`.
- Pluggable configuration via `AirtableClient.configure`: a logger and an
  `on_request` instrumentation callback.

### Changed

- Namespace renamed from `Airtable` to `AirtableClient`, and the gem from
  `airtable` to `airtable_client`. `AirtableClient.new(token)` replaces
  `Airtable::Client.new(token)`; nested classes move with it
  (`AirtableClient::Table`, `AirtableClient::Error`). The gem no longer
  conflicts with the `airtable` gem.
- HTTP transport replaced: HTTParty removed in favour of Ruby's built-in
  `Net::HTTP`, with persistent connections.
- The gem now has zero runtime dependencies and requires Ruby >= 3.1 (tested
  on 3.1, 3.2, 3.3, and 3.4).

### Removed

- ActiveSupport runtime dependency.
- NewRelic and Rails coupling.

[unreleased]: https://github.com/Davidslv/airtable_client/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Davidslv/airtable_client/releases/tag/v0.1.0
