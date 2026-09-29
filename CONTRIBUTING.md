# Contributing to airtable_client

Thanks for your interest in contributing. This document explains how to get set
up, what is expected of changes, and how to propose larger work.

## Development setup

```sh
git clone https://github.com/Davidslv/airtable_client.git
cd airtable_client
bundle install
bundle exec rake
```

`bundle exec rake` runs the default task, which is the Minitest suite. You need
Ruby 3.1 or newer; CI runs the suite on Ruby 3.1, 3.2, 3.3, and 3.4.

## Tests

- Tests use Minitest with WebMock. WebMock blocks all live HTTP, so the suite
  never hits the real Airtable API. Keep it that way: stub every request your
  test makes.
- Every change must come with tests. Bug fixes should include a test that fails
  without the fix; new behaviour should be covered by tests that describe it.
- Run the full suite with `bundle exec rake` before opening a pull request.

## Zero runtime dependencies

This gem has zero runtime dependencies, on purpose. The only dependencies are
development-time ones (bundler, minitest, rake, webmock).

Pull requests that add a runtime dependency need a strong justification: what
the dependency provides, why it cannot reasonably be implemented in the gem
itself, and what it costs consumers. Expect the default answer to be no.

## Commits and pull requests

- Keep commits small and focused on one concern each. If a change does two
  things, split it into two commits.
- Write commit subjects in the imperative mood ("Add retry on 503", not "Added"
  or "Adds"), and use the body to explain why the change is needed, not just
  what it does.
- Pull requests should describe the problem being solved and how the change
  solves it. Small, reviewable pull requests are merged faster than large ones.

## Proposing larger changes

For anything beyond a small fix — new features, API changes, behavioural
changes — please open a GitHub issue first and describe what you want to do and
why. That avoids spending effort on work that may not fit the gem's direction.

## Code of conduct

By participating in this project you agree to abide by the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Releasing (maintainers)

Releases publish from GitHub Actions through RubyGems trusted publishing, so no
API key is needed. Bump `lib/airtable_client/version.rb`, date the CHANGELOG
entry, commit to `main`, then push a matching tag:

```sh
git tag v0.2.0 && git push origin v0.2.0
```

`.github/workflows/release.yml` checks the tag matches the version, runs the
tests, and pushes the gem.
