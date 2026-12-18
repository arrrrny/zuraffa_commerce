# Chore Implementation: Live Vendure integration suite

- **Slug**: vendure-live-integration
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: partial

## Summary

Built the offline half of the Vendure conformance suite: a local fake Shop API server driving the real `HttpGraphqlTransport`, the wire-contract behaviors, the API-key/channel header mapping, and the env-gated live test. The live leg cannot be proven while `commerce.zuraffa.com` answers Cloudflare 530/1033.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/support/fake_vendure_server.dart` | added | records requests; plays scripted GraphQL replies, delays and statuses |
| `test/vendure/vendure_wire_test.dart` | added | U1-U10: auth propagation, success decode, GraphQL error envelope contract, HTTP 500, malformed JSON, deadline, cancellation, variables, subscription-unsupported contract, POST/JSON shape |
| `test/vendure/vendure_channel_auth_test.dart` | added | U11-U14: `vendure-api-key` header, absence when unset, channel token, custom header key |
| `test/vendure/live_vendure_test.dart` | added | env-gated (`VENDURE_ENDPOINT`/`VENDURE_API_KEY`); skips cleanly today |

## Verification

- Commands run: `flutter test test/vendure/` → 14 passed, 2 skipped (live); each file green.
- Manual checks: the fake server's recorded requests assert the real header/path/document.

## Deviations from Assessment

- The live server is unreachable (Cloudflare 530, error 1033) - the live test is parked, not proven.

## Follow-ups

- When the origin returns: export `VENDURE_ENDPOINT=https://commerce.zuraffa.com/shop-api` and `VENDURE_API_KEY=<key>` and run the live test; then file any misfire as a GitHub issue with acceptance-criteria checkmarks.
- The `VendureChannelInterceptor` sends the key in `vendure-api-key`; Vendure's standard APIKeyStrategy reads `Authorization: Bearer`. The live run must decide which the server accepts - a candidate misfire.
- Deeper domain mapping (products/orders/cart through the fake port) is the next slice.
