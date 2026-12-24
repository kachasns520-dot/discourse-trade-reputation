# Changelog

All notable changes to `discourse-trade-reputation` are documented here.
This file starts at `1.0.0`; earlier development happened on `main` without
tags and is summarized at the end (30 commits, 2026-08-26 → 2026-08-31).

## [1.0.0] - 2026-12-25

### Added

- Feedback bound to verified completed marketplace transactions.
- Server-derived reviewee (the other transaction participant), one feedback per
  reviewer per transaction.
- `/u/:username/trade` reputation dashboard: all-time totals, 30-day / 6-month /
  1-year windows, paginated history.
- Public feedback detail revalidated against the marketplace contract.
- Staff moderation: invalidate feedback with a required reason, keeping the
  audit record.
- Chinese (zh_CN) localization, alongside English and Turkish.
- Boot-time dependency guard: refuses to run when `discourse-marketplace` is
  missing or older than the contract version it needs.

### Changed

- Reputation aggregates only count feedback whose transaction is still
  completed. Feedback whose transaction was invalidated, deleted, or rolled
  back is marked `orphaned` and excluded from public totals.
- Feedback creation respects silenced and suspended accounts.
- Feed pagination is capped to prevent deep-offset scans.

### Fixed

- Orphaned feedback could previously stay in reputation totals while its detail
  page returned 404.
- Duplicate feedback is rejected by both a model validation and a unique index.

### Internal

- Locale parity check for `zh_CN`.
- ESLint and Stylelint configuration, matching the marketplace plugin.

## Pre-release development (2026-08-26 → 2026-08-31)

- Feedback model, migrations, unique index, and moderation fields.
- Marketplace contract consumption with a version check.
- Profile dashboard, feedback submission and detail routes.
- Mobile-first layouts and light/dark theme support.
