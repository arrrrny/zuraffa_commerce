# Chore Assessment: Live Vendure integration test suite

- **Slug**: vendure-live-integration
- **Created**: 2026-12-18
- **Source**: pasted text (goal request)
- **Verdict**: in scope
- **Size**: large

## Report (summarized)

The user provided a live Vendure site (`commerce.zuraffa.com`) and a superadmin API key, and asked for a whole-suite chore (`chore-whole`) that thoroughly tests the umbrella's exported `zuraffa_vendure` and `zuraffa_graphql` surfaces, covering every possible scenario with complete TDD, reporting every misfire as a GitHub issue with acceptance-criteria checkmarks, and continuing with workarounds until the Vendure integration is feature-complete.

The key was supplied in the conversation and is treated as a runtime secret: it is only passed through the `VENDURE_API_KEY` environment variable, never written into the repository, tests or logs.

## Summary

Build (TDD-first) a thorough conformance suite for the GraphQL transport and the Vendure domain mapping that `zuraffa_commerce` exports, run it against a local fake Vendure HTTP server, and add a live-endpoint integration test gated on `VENDURE_ENDPOINT` / `VENDURE_API_KEY`. This is a chore: it adds test and harness coverage over existing packages, no new product capability.

## Constitution Check

- **No banned dependencies**: the suite adds none - `HttpServer` is `dart:io` and the fakes come from the fleet's own testing surfaces.
- **100% zorphy/zfa domain**: no domain types are added; fixtures use the generated entities.
- **Typed failures**: the suite asserts that only `AppFailure` escapes every boundary.
- **TDD**: each scenario is a behavior on the test list with red-green evidence.
- **No secrets in the repo**: the API key stays in the environment (constitution: never write a secret).

## Affected Paths

- `lib/commerce.dart` - exports `zuraffa_graphql` and `zuraffa_vendure` (the surfaces under test).
- `lib/src/bundle/fake_graphql_transport.dart` - the offline transport used as a fixture.
- `test/fake_graphql_transport_test.dart`, `test/bundle_test.dart`, `test/acceptance/bundle_swap_test.dart` - the existing transport-level tests to extend.
- `example/test/acceptance/vendure_swap_acceptance_test.dart` - the existing endpoint-swap acceptance.
- New: `test/vendure/` (wire suite), `test/vendure/live_vendure_test.dart` (env-gated), `test/support/fake_vendure_server.dart`.
- `doc/fleet-misfires.md` and GitHub issues - every misfire report.

## Proposed Approach

**Preferred**:

1. A local fake Vendure over `HttpServer` that speaks GraphQL: it records requests (method, path, headers, body) and answers scripted envelopes - success, field errors, top-level errors, partial data, HTTP 4xx/5xx, malformed JSON, slow responses, and a paginated product list.
2. Drive the real `HttpGraphqlTransport` (and `FakeGraphqlTransport` where it is the seam) against it, one behavior per test: auth header propagation and rejection, success decoding, every error envelope, timeout, retry/backoff, dedupe of idempotent requests, breaker opening, cancellation, subscription streaming, pagination, and the Vendure domain mapping (products, orders, customers, cart mutations) through the fake GraphQL port.
3. A live test `test/vendure/live_vendure_test.dart`: skipped unless `VENDURE_ENDPOINT` and `VENDURE_API_KEY` are set; it probes `activeChannel`, lists products, and runs one read-only cart flow. The endpoint is currently unreachable (Cloudflare 530 / error 1033), so this test is written and parked until the origin is back.
4. Every failure traced to a fleet package becomes a recorded misfire (`doc/fleet-misfires.md`) and a GitHub issue with acceptance-criteria checkmarks, with a workaround applied in the suite so the integration stays feature-complete.

**Paths likely to change**:
- `test/support/fake_vendure_server.dart` (new)
- `test/vendure/*_test.dart` (new)
- `doc/fleet-misfires.md`

**Verification to run**:
- `flutter test test/vendure/`
- `flutter test` (whole root suite)
- the live test once `VENDURE_ENDPOINT`/`VENDURE_API_KEY` are set and the origin answers

## Risks & Considerations

- **The live origin is down right now** (Cloudflare error 1033): the live test cannot be proven this turn; it is gated and parked, and the suite proceeds against the fake.
- **Secret handling**: the API key is a superadmin credential. It stays in the environment only; a log or test that echoes it would be a security finding.
- **Fleet drift**: `zuraffa_graphql`/`zuraffa_vendure` move between dev releases; the suite pins exact signatures by reading the local checkout first (the ZC-004/005 practice).
- **Blast radius**: test-only files plus one docs file; no published surface changes.

## Open Questions

- None blocking. The endpoint outage is tracked, not a clarification.
