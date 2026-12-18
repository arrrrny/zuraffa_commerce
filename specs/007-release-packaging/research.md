# Phase 0 Research: ZC-007

## D1. Publish preflight

- **Decision**: `scripts/release_checklist.sh` runs `dart pub publish --dry-run`, `zci publish-check` and `zci manifest-check` in order, recording each result, and stops on the first red.
- **Rationale**: FR-001..FR-003 / SC-001-SC-002; a recorded preflight is repeatable, and the manifest check is proven non-vacuous by injecting a path override once.
- **Alternatives considered**: running the commands by hand per release (not reproducible, not auditable).

## D2. Ecosystem guide

- **Decision**: the root README becomes the guide with one section per barrel (`zuraffa_commerce.dart` + the six sub-barrels), a snippet per barrel, and four walkthroughs: X-Ray E2E, TUI, Vendure swap, demo scenarios. `ARCHITECTURE.md` carries the structural explanation and `example/README.md` the demo.
- **Rationale**: FR-004..FR-006 / SC-003; a fat umbrella's README is its product.
- **Alternatives considered**: docs under `docs/` only (the package front page would stay empty).

## D3. Live Vendure swap validation

- **Decision**: a test drives `ZuraffaCommerceBundle` twice: with `ZuraffaCommerceConfig(vendureEndpoint: <stub>)` asserting the transport targets that URI, and with an unreachable URI asserting a typed failure that names it. A local `HttpServer` stub answers the GraphQL probe so the success path is real.
- **Rationale**: FR-008 / SC-004; the seam is `ZuraffaCommerceConfig`, and a local stub keeps the test offline and deterministic.
- **Alternatives considered**: a live demo Vendure (network, credentials, non-deterministic); a double at the transport (would not prove the config reaches it).

## D4. Publish and tag are human-gated

- **Decision**: the release actions are specified and their preconditions recorded; the agent stops at the preflight and waits for the maintainer's authorization before `dart pub publish` and tagging `master`.
- **Rationale**: FR-007; publishing is irreversible and outward-facing (the risky-actions rule).
- **Alternatives considered**: auto-publishing in CI on tag (still a maintainer decision, but it is a pipeline change, not this phase).

## D5. Docs are verified, not just written

- **Decision**: each command shown in the docs is run once from the checklist (a `DOCS_COMMANDS` list), and a mismatch is a failure.
- **Rationale**: FR-004's "runs as written" is only true if something runs it.
- **Alternatives considered**: eyeballing the docs (they rot silently).
