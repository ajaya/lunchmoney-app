# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.9.2] - 2026-12-30

### Fixed

- `lunchmoney server` crashed when run from the installed gem: its banner referred to Bundler, which an
  installed gem does not load.

### Added

- CI installs the built gem outside the bundle and starts the MCP server, so an installed-gem failure
  fails CI.

## [2.9.1] - 2026-12-30

First release on RubyGems.

### Added

- Works as an installed gem: `gem install lunchmoney-ruby`. Outside a git checkout the CLI runs without
  Bundler and keeps its token in `~/.config/lunchmoney/.env` (`$LUNCHMONEY_CONFIG_DIR`, `$XDG_CONFIG_HOME`).
- SECURITY.md (private vulnerability reporting), CONTRIBUTING.md, issue and pull request templates,
  and Dependabot for Bundler and GitHub Actions.
- Releases publish through RubyGems trusted publishing (OIDC) when a `v*` tag is pushed.
- `Gemfile.lock` is committed; the SDK comes from RubyGems (`lunchmoney-sdk-ruby` >= 2.9.1).

### Fixed

- The gemspec no longer loads Zeitwerk, so `bundle install` works on a clean machine (CI, Docker).
- Gem metadata points at github.com/ajaya/lunchmoney-app and requires MFA for pushes.
- HTTP MCP server: calls no longer fail with "Invalid session ID". mcp 0.8 under WEBrick dropped
  each session about 30 seconds after the client opened its SSE stream, and then answered 400
  instead of 404, so clients never re-initialized. The server is now stateless and issues no sessions.

### Changed

- MCP: `mcp` 0.8 → 1.15 (protocol 2026-07-28; older protocol versions still negotiate). The HTTP
  transport is stateless with JSON responses and rejects non-loopback `Host` headers (DNS rebinding protection).
- HTTP server: Puma 8 replaces WEBrick and rackup.
- Ruby 4.0.10 (`mise.toml`, `.ruby-version`, Dockerfile, CI); gemspec requires Ruby >= 3.4.
- Dependencies updated to their latest releases, including minitest 6, mocha 4, webmock 6 and terminal-table 4.

## [2.9.0] - 2026-03-12

### Added

- Thor CLI with subcommands for all Lunch Money resources (transactions, categories, accounts, tags, recurring items, summary, user)
- MCP server exposing all operations as Model Context Protocol tools
- Shared three-layer API backend used by both CLI and MCP interfaces
- SQLite caching for API responses
- Foreign key resolver (`--resolve`) for hydrating category, tag, and account references
- `--json` flag on all CLI commands for machine-readable output
- `--resolve` flag on transaction commands to expand foreign key IDs to full objects
- `login` / `logout` commands for token management
- `server config --claude` command to generate MCP configuration snippets
- Configurable logging (`LUNCHMONEY_LOG_LEVEL`, `LUNCHMONEY_LOG_OUTPUT`)
- Docker support with `docker compose`
- GitHub Actions CI and release workflows

[2.9.0]: https://github.com/ajaya/lunchmoney-ruby/releases/tag/v2.9.0
