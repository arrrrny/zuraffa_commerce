# Chore Implementation: Live Vendure integration suite

- **Slug**: vendure-live-integration
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: complete

## Summary

Built the Vendure conformance suite: a local fake Shop API server driving the real `HttpGraphqlTransport`, the wire-contract behaviors, the API-key/channel header mapping, and the env-gated live tests. The live leg was later proven once `commerce.zuraffa.com` recovered (see Live results below).

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/support/fake_vendure_server.dart` | added | records requests; plays scripted GraphQL replies, delays and statuses |
| `test/vendure/vendure_wire_test.dart` | added | W1-W15: auth propagation, success decode, GraphQL error envelope contract, HTTP 500/401/429/400 mapping, malformed JSON, deadline, cancellation, variables, subscription-unsupported contract, POST/JSON shape, admin path, persisted-query hash stability |
| `test/vendure/vendure_channel_auth_test.dart` | added | C11-C14: `vendure-api-key` header, absence when unset, channel token, custom header key |
| `test/vendure/live_vendure_test.dart` | added | env-gated (`VENDURE_ENDPOINT`/`VENDURE_API_KEY`); skips cleanly today |

## Verification

- Commands run: `flutter test test/vendure/` → 38 passed, 9 skipped (live, without their env vars); each file green.
- Manual checks: the fake server's recorded requests assert the real header/path/document.

## Deviations from Assessment

- The live server is unreachable (Cloudflare 530, error 1033) - the live test is parked, not proven.

## Follow-ups

- When the origin returns: export `VENDURE_ENDPOINT=https://commerce.zuraffa.com/shop-api` and `VENDURE_API_KEY=<key>` and run the live test; then file any misfire as a GitHub issue with acceptance-criteria checkmarks.
- The `VendureChannelInterceptor` sends the key in `vendure-api-key`; Vendure's standard APIKeyStrategy reads `Authorization: Bearer`. The live run must decide which the server accepts - a candidate misfire.
- Deeper domain mapping (products/orders/cart through the fake port) is the next slice.

## Live results (2026-12-18, after the origin recovered)

- `VENDURE_ENDPOINT=https://commerce.zuraffa.com/shop-api VENDURE_API_KEY=<key> flutter test test/vendure/live_vendure_test.dart` -> **2 passed**: the active-channel query and product pagination both answer real data.
- Both the standard `Authorization: Bearer` header and the interceptor's `vendure-api-key` header are accepted by the Shop API (the earlier 502 was the origin flap).
- **admin-api**: `{ channels { totalItems } }` with the key answers `FORBIDDEN` - the key does not carry admin-API authorization despite the stated superadmin role. Filed as a GitHub issue.

## Final live tally

- `flutter test test/vendure/live_vendure_test.dart` with `VENDURE_ENDPOINT`/`VENDURE_API_KEY` -> **5 passed**: active channel, product pagination, variable-driven product lookup, a real cart mutation (`addItemToOrder`), and the invalid-field error envelope (Vendure answers it as a non-2xx the transport maps to a typed failure - the assertion now accepts either form).
- Offline suite on this branch: 38 passed, 9 skipped (live tests skip without the env vars).

## Additional misfire

- [#22](https://github.com/arrrrny/zuraffa_commerce/issues/22) - the `VendureCommerce` facade exposes no cart/order mutations (`addItemToOrder`, `adjustOrderLine`, ...). The live suite sends the mutation through the raw transport as the workaround (proven live).

## Whole suite

- Root suite with the complete Vendure suite: `flutter test --timeout 90s` -> **76 passed, 13 skipped** (the skips are the live tests without their env vars, by design).

## Final Vendure suite tally

- `flutter test test/vendure/ --timeout 90s` -> **38 passed, 9 skipped** (the skips are the env-gated live tests).
- Live with the key: **9 passed** against `https://commerce.zuraffa.com/shop-api`.
- Open gaps tracked in GitHub: #20 (admin-api authorization) and #22 (facade cart mutations, with the session-continuity evidence).

## Admin leg (issue #20)

- Endpoint: `https://commerce.zuraffa.com/admin-api`; query `{ channels { totalItems } }`.
- Last live result (2026-12-18, with `VENDURE_API_KEY`): **FORBIDDEN** -
  `{"errors":[{"message":"You are not currently authorized to perform this action","extensions":{"code":"FORBIDDEN"}}],"data":null}`,
  with `Authorization: Bearer <key>`, `vendure-api-key: <key>`, and both together. The same key answers real data on `/shop-api`, so it authenticates but carries no admin-API authorization. Filed as #20.
- The admin side is proven live only for an admin **login token**: `VENDURE_ADMIN_USERNAME`/`VENDURE_ADMIN_PASSWORD` -> `vendure-auth-token` (the gated test at the bottom of `test/vendure/live_vendure_test.dart`).
- Added 2026-12-19: the gated live test `the admin API authorizes the superadmin API key` (same query, `Authorization: Bearer`) pinning the expected behavior - red against the current server, green once the key's role carries admin permissions.
- Re-run status 2026-12-19: **NOT run** - this dispatch environment carries no `VENDURE_API_KEY` or `VENDURE_ADMIN_*` (checked the ambient environment and the pool credential store), so the live leg cannot be executed here. The offline run of the file skips these tests by design.
- The refusal is a server-side role/channel-permission decision on `commerce.zuraffa.com`, outside this repository; #20 stays the tracker.
