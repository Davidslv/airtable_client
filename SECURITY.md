# Security Policy

## Threat model

airtable_client is a client library for the Airtable REST API. The
security-relevant facts about how it behaves:

- The gem sends your Airtable personal access token as an
  `Authorization: Bearer` header to `https://api.airtable.com` only, and always
  over TLS. It does not send the token anywhere else.
- Tokens are never written to logs. The optional logger and the `on_request`
  instrumentation callback do not receive credential material.
- The gem executes no remote or dynamic code. It has zero runtime dependencies,
  so there is no transitive dependency surface beyond the Ruby standard
  library.
- `AirtableClient.escape_formula_value` is provided to help callers escape values
  interpolated into Airtable formulas, reducing the risk of formula injection.
  Callers building formulas from untrusted input should use it.

Things the gem cannot protect you from: how you store your token, what you do
with data returned by the API, and the security of Airtable's own service.

## Supported versions

| Version          | Supported |
| ---------------- | --------- |
| latest 0.x       | Yes       |
| older 0.x        | No        |

Only the latest 0.x release receives security fixes. Please upgrade before
reporting.

## Reporting a vulnerability

Please report vulnerabilities privately via GitHub Security Advisories on this
repository: go to the **Security** tab and choose **Report a vulnerability**.

Do **not** open a public issue for a security problem.

This project has a single maintainer working on a best-effort basis, so there
is no guaranteed response time, but private reports will be read and taken
seriously.
