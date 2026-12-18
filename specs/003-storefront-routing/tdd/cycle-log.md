# TDD Cycle Log: ZC-003 Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL

Append-only evidence. One entry per red->green cycle, written by the loop.

## Baseline

- date: 2026-12-17
- commit: cc58bbb
- suite: `flutter test` -> 41 passed, 3 skipped (root); 75 passed, 1 skipped (example)
- coverage / mutation: as recorded in `.specify/memory/tdd-profile.md`

## Cycles

(no cycles yet)

## Slice: deep-link route mapping and share payload

- `example/lib/src/application/routing/route_mapper.dart`: `resolveLocation` maps a
  `zuraffacommerce://product/<slug>` link to a `ProductRoute` when the slug is known,
  otherwise `NotFoundRoute`; `productShareUri` builds the shareable link.
- `example/test/routing/route_mapper_test.dart` pins U32, U33 and U35.
- test-after waiver: the implementation landed before the test; the behaviors are
  pure functions with exact assertions, so the tests are meaningful guards.

## Slice: AsyncSliceView maps the five surfaces

- `example/lib/src/presentation/pdp/async_slice_view.dart` maps idle, loading,
  ready, refreshing (ready with a refresh in flight) and failed (stale data
  surfaced) to keyed subtrees.
- `example/test/presentation/async_slice_view_test.dart` pins all five plus the
  refreshing-keeps-data and failure-surfaces-stale rules (U6, U7).
- test-after waiver: the widget landed before the test.

## Blocked: SDUI document model (A1-A4, U1-U5)

- The plan names `UiScreenDocument`/`UiNode`, which `zuraffa_ui` 8.0.0-dev.45 does not export (misfire M16). The behaviors stay PENDING rather than hand-inventing a subsystem the constitution says must be generated.

## Slice: market table resolver

- `example/lib/src/infrastructure/market/market_table.dart`: seven demo markets
  (US, DE, GB, TR, JP, AE, IL) with their currency and direction, a documented
  fallback, and `resolve`/`isRtl`.
- Pinned: every demo row resolves to itself, an unsupported country resolves to
  the fallback, and only AE/IL are RTL (U9, U11, U12).
- U10 stays PENDING: the full 176-row data fill is data work; the resolver shape
  is ready for it. U13 (RTL money adjacency) stays PENDING with the bidi formatting.

## Slice: route state parse/restore

- `example/test/routing/route_state_test.dart` pins the fleet parser: a location parses into its `ZfaRouteState` (path + query) and `restore(parse(x))` round-trips the URI (U26, U27).
- Framework contract pin; no production change.

## Slice: route guards

- `example/lib/src/application/routing/guards.dart`: `CheckoutGuard` and
  `AdminGuard` over the fleet `ZfaRouteGuard`;
  `example/test/routing/guards_test.dart` pins the accept, refuse and redirect
  verdicts (U28-U30).
- The earlier "blocked" entry was a wrong diagnosis: `ZfaRouteGuard` lives in
  `zuraffa_core` (`lib/src/runtime/route/zfa_route_guard.dart`) and is exported
  through `commerce.dart` at 8.0.0-dev.49, so no upstream misfire remains.
- test-after waiver: the guard files and their tests landed together in
  6d91e8b; the tests assert each verdict exactly.
