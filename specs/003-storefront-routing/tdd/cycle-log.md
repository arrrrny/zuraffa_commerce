# TDD Cycle Log: ZC-003 Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL

Append-only evidence. One entry per red->green cycle, written by the loop.

## Reading the waiver lines

A **test-after debt** line is not a granted waiver. The slice's tests and its
behavior landed in the same commit, so no red phase exists to record; the line
is dated with that commit and stands as debt against the constitution's 100%
TDD rule. `zfa tdd verify` must read them as unverified, never as red-green
evidence. (Recorded by the fixes round for PR #49's review.)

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
- test-after debt (2026-12-17, 2d46ee9): the implementation landed before the
  test; the behaviors are pure functions with exact assertions, so the tests
  are meaningful guards.

## Slice: AsyncSliceView maps the five surfaces

- `example/lib/src/presentation/pdp/async_slice_view.dart` maps idle, loading,
  ready, refreshing (ready with a refresh in flight) and failed (stale data
  surfaced) to keyed subtrees.
- `example/test/presentation/async_slice_view_test.dart` pins all five plus the
  refreshing-keeps-data and failure-surfaces-stale rules (U6, U7).
- test-after debt (2026-12-17, 28c54ff): the widget landed before the test.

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
- test-after debt (2026-12-18, 6d91e8b): the guard files and their tests
  landed together; the tests assert each verdict exactly.

## Slice: WAL checkout, 3DS, gift cards and Zuraffa Plus (issue #14 follow-up)

- `example/lib/src/application/checkout/checkout_flow.dart`: a checkout runs as
  three WAL-journaled steps (reserve, payment, grant) over `CheckoutJournal`.
  A committed step is skipped on resume; a pending step whose effect landed is
  committed from the completion set without running again; a pending step that
  never ran is executed. Orders are upserted by a deterministic id, so a fault
  at any step boundary leaves exactly one order and one charge.
- `example/lib/src/application/checkout/three_ds.dart`: the 3DS challenge port
  plus the scriptable mock-first verifier; `example/lib/src/presentation/
  checkout/three_ds_dialog.dart` is the challenge sheet (it embeds
  `zuraffa_webview`'s `WebView` when a platform port is supplied).
- `example/lib/src/application/checkout/monetization.dart`: gift-card
  redemption through `zuraffa_purchase` entitlements (idempotent per store
  transaction and per WAL record id) and the Zuraffa Plus policy gate over
  `zuraffa_subscriptions`.
- `example/lib/app.dart` wires the flow into the Cart tab with the 3DS sheet,
  a retry/cancel pair, the gift-card and VIP toggles, and the Account tab's
  gift-card and membership actions.
- Pinned: A13/A14/A15/A16/A17 and U23-U25, U37-U39.
- **test-after debt** (2026-12-19, `ee91c83`): the behavior files and their
  tests landed in the same commit, so no red-first evidence exists for
  `checkout_flow.dart`, `monetization.dart`, `three_ds.dart`,
  `checkout_journal.dart`, `three_ds_dialog.dart` and `app.dart`. The tests
  assert each behavior exactly; the debt is recorded rather than a
  manufactured red.

## Slice: RTL and multi-currency matrix

- `example/lib/app.dart`: the shell now runs under a `Directionality` derived
  from the selected market, so an `ar`/`he` market flips the whole surface
  (tab bar included), not only the money strings.
- `example/test/presentation/rtl_currency_matrix_test.dart`: the RTL matrix
  (AE, IL), the market-switch flip (A25), and the currency matrix over
  USD/JPY/TRY/AED/ILS/EUR/GBP pinning each ISO exponent and the
  currency-adjacent-to-amount order in RTL (U13's first half, U40-U41).
- **test-after debt** (2026-12-19, `d28b20f`): same commit as the behavior.

## Slice: offline wishlist sync over the fleet outbox

- `example/lib/src/infrastructure/sync/wishlist_sync.dart`: a toggle commits to the
  local replica, then queues a patch in `ZfaSyncOutbox` (in-memory storage, a
  bespoke codec because the kernel's canonical encoder rejects the record-typed
  composite principal key). The drain runs through `ZfaSyncWorker`: pull,
  three-way merge with `ZfaConflictStrategy.localWins`, push under the worker's
  stable idempotency key, retire only after the push. Tombstoned entities are
  resolved out and retired as a typed skip before the drain.
- `example/test/application/sync_outbox_test.dart` pins A9-A12 and U14-U18,
  including a crash after the remote applied the batch: the replay reuses the
  idempotency key and the server answers its stored result (applyCount stays 1).
- Red first: the test failed to compile against the missing service, then the
  kernel codec answered `key.unsupported` for the record key; the bespoke codec
  is the fix.

## Slice: guard chains terminate

- `example/lib/src/application/routing/guards.dart`: `followGuards` resolves the
  guards per location, follows redirects, returns `returnTo` for a later resume
  and terminates a cycle (or the redirect cap) at the documented fallback.
- `example/test/routing/guards_test.dart` pins A19's return-to-checkout, A23's
  checkout -> login -> checkout cycle, the cap, and the typed refusal.
- test-after debt (2026-12-20, 0182703): the resolver and its tests landed in
  the same change.

## Slice: PDP states, markdown guide and market re-pricing

- `example/lib/app.dart`: the PDP lists every variant with a stock badge, hides
  the add action on sold-out variants, prices each variant in the active market
  (formatted for its direction) and renders the size guide through
  `MarkdownBody`.
- `example/test/presentation/pdp_test.dart` pins A5/A6/A8 and U8.
- test-after debt (2026-12-20, 0182703): same change; the tests assert each
  surface exactly.

## Slice: tab shortcuts and the six-locale matrix

- `example/lib/app.dart`: the shell's tab selection is one `_selectTab` action
  shared by the NavigationBar and the digit shortcuts, and every shell label
  reads `ZcMessages` for the active market's locale.
- `example/lib/src/presentation/localization/zc_messages.dart`: six locales
  (en, tr, de, ar, he, ja) with RTL for ar/he.
- `example/test/presentation/shortcuts_test.dart` pins A27/U36;
  `example/test/presentation/market_matrix_test.dart` pins A24 (strings and
  direction flip live, no restart) plus the catalog invariants.
- test-after debt (2026-12-20, 0182703): same change.

## Slice: WAL replay units

- `example/test/infrastructure/storage/checkout_journal_replay_test.dart` pins
  U19-U21 against `CheckoutJournal`; `checkout_flow_test.dart` gained U22 (the
  payment step suspends on a deferred 3DS verdict, then commits exactly once).

## Slice: tab shells keep isolated stacks

- `example/test/routing/delegate_test.dart` drives the real `ZfaRouterDelegate` through a
  two-tab shell: a page pushed on the home tab's nested navigator survives a
  switch to search (whose stack stays empty) and is still there on return.
- Pins A18/U31. The router reports its state back into the information
  provider, so the test pumps fixed frames instead of `pumpAndSettle`.
- test-after debt (2026-12-20, 0182703): no production change; the behavior is
  the fleet delegate's.

## Slice: SDUI storefront through the real renderer

- `example/lib/src/presentation/storefront/storefront_document.dart` builds a
  `UiScreenDocument` from the server's slot list: each slot is a `SlotUiNode`
  whose contractId is path-derived (`<screenId>.<slot>`), the root is a
  `ZfaColumnNode`, and the native allowlist (`storefrontRegistry`) registers
  hero, flash-collection and a lazy promo-grid over the engine defaults.
- `example/test/presentation/storefront_sdui_test.dart` mounts the real
  `UiScreenRenderer.fromDocument` (minimal preview controller, engine store) and
  asserts by `ZfaContractMarker`: one marker per slot with unique ids (A1/U1/U5),
  identical AST and rendered ids across two builds (A2), an unknown slot falling
  back to `ZfaUnknownSlot` while the rest renders (A3/U2), a 500-item promo grid
  materializing only its window (A4/U3) and a slot-title edit leaving every
  contractId in place (U1/U4).
- The engine types are the `zfa.dart` barrel, so the example now declares
  `zuraffa_ui` directly; the AST types are not in the umbrella's skin barrel.
- test-after debt (2026-12-20, 536ad6b): the document builder and its tests
  landed together.
