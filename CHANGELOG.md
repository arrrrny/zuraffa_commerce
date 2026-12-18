# Changelog

All notable changes to `zuraffa_commerce` are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [8.0.0-dev.50]

### Added

- The fat umbrella bundle: root and six sub-barrels (`commerce`, `ui`, `plugins`,
  `ai`, `native`, `testing`) over the Zuraffa v8 fleet, with the first-owner rule
  for name collisions.
- `ZuraffaCommerceBundle` (a `ZfaModule`) and `ZuraffaCommerceConfig` - mock-first
  by default, one-line live Vendure swap through `vendureEndpoint`.
- `CommerceBrowserAgentPort` with a five-state mock adapter.
- The Shopify-like example: five-tab shell, six markets with RTL, five scenario
  states, generated domain archetypes and intents, tenant-scoped stores, an
  approval-gated agent surface, OCR routing, a time-bounded promo/VAT engine, a
  studio service and a `commerce_tui` console.

### Changed

- `docs/` moved to `doc/` (pub packaging convention).

### Known issues

- Upstream fleet misfires are recorded in `doc/fleet-misfires.md` with their
  workarounds.
