---
feature: 003-storefront-routing
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 27
planned_at: cc58bbb
updated_at: cc58bbb
suite_baseline: green
---

# Test List: ZC-003 Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL

## Outer loop: acceptance behaviors

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| A1  | A home document renders one node per slot with stable contract ids      | US1.1, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A1/U1/U5 one rendered node per slot with unique stable ids` |
| A2  | Two renders of one document are identical                               | US1.2, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A2 two renders of one document are identical` |
| A3  | An unknown slot type degrades to the fallback and the rest renders      | US1.3, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A3/U2 an unknown slot degrades to the fallback` |
| A4  | A 500-item grid builds only the visible window                          | US1.4, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A4/U3 a 500-item promo grid builds only the visible window` |
| A5  | Every variant is a swatch with a badge; out-of-stock is not addable     | US2.1, FR-002 | example | DONE | `example/test/presentation/pdp_test.dart::A5/U8 an out-of-stock variant exposes no add action` |
| A6  | Markdown size-guide blocks appear in the tree                           | US2.2, FR-002 | example | DONE | `example/test/presentation/pdp_test.dart::A6 markdown size-guide blocks appear in the tree` |
| A7  | Each of the five async states has a distinct surface                    | US2.3, FR-002 | example | DONE | `example/test/presentation/async_slice_view_test.dart::the five AsyncSlice variants map to distinct widgets` |
| A8  | A market change re-renders the price without refetching                 | US2.4, FR-002 | example | DONE | `example/test/presentation/pdp_test.dart::A8 a market change re-prices the PDP without reloading` |
| A9  | An offline toggle updates the store and queues the write                | US3.1, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A9/U14 an offline toggle updates the store and queues the write` |
| A10 | Reconnect drains the queued write once                                  | US3.2, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A10/U15 reconnect drains the queued write once and empties the outbox` |
| A11 | A conflict merges local-wins                                            | US3.3, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A11/U16 a conflict merges local-wins and stores the merged value` |
| A12 | A crash mid-drain applies nothing twice                                 | US3.4, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A12/U18 a crash mid-drain applies nothing twice` |
| A13 | Every checkout step is journaled and resumable                          | US4.1, FR-004 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A13 every checkout step is journaled and committed in order` |
| A14 | The 3DS webview verdict confirms the payment once                       | US4.2, FR-005 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A14 a fault after the 3DS effect charges once on resume` |
| A15 | A gift card redeems its entitlement once                                | US4.3, FR-006 | example | DONE | `example/test/application/checkout/monetization_test.dart::A15 a gift card credits its value once` |
| A16 | The VIP promo is locked without a subscription and unlocked with one    | US4.4, FR-007 | example | DONE | `example/test/application/checkout/monetization_test.dart::A16 the VIP promo is locked without a subscription` |
| A17 | A cancelled checkout restores the cart                                 | US4.5, FR-004 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A17 a cancelled checkout restores the cart and never resumes` |
| A18 | Each tab keeps its nested back stack                                    | US5.1, FR-008 | example | DONE | `example/test/routing/delegate_test.dart::A18/U31 each tab keeps its nested back stack` |
| A19 | `/checkout` redirects unauthenticated users and returns afterwards     | US5.2, FR-008 | example | DONE | `example/test/routing/guards_test.dart::a checkout redirect returns to the checkout afterwards` |
| A20 | `/admin/*` refuses non-admins with a typed verdict                      | US5.3, FR-008 | example | DONE | `example/test/routing/guards_test.dart::a non-admin is refused without a redirect` |
| A21 | A cold-start product link opens the PDP                                | US5.4, FR-009 | example | DONE | `example/test/routing/route_mapper_test.dart::a known product link resolves to its route` |
| A22 | Share invokes the OS sheet with the product URL                        | US5.5, FR-009 | example | DONE | `example/test/routing/route_mapper_test.dart::the share payload is the product URL` |
| A23 | A redirect loop terminates in the documented fallback                  | FR-008 | example | DONE | `example/test/routing/guards_test.dart::a redirect cycle terminates in the documented fallback` |
| A24 | Each of the six locales updates strings and direction without restart  | US6.1, FR-010 | example | DONE | `example/test/presentation/market_matrix_test.dart::A24 every demo market re-renders strings and direction live` (he has no selectable market; its RTL is pinned by the catalog test) |
| A25 | `ar`/`he` render the whole surface RTL                                 | US6.2, FR-010 | example | DONE | `example/test/presentation/rtl_currency_matrix_test.dart::A25 the market switch flips the whole surface` |
| A26 | An unsupported country falls back to the documented market             | US6.3, FR-010 | example | DONE | `example/test/infrastructure/market_table_test.dart::an unsupported country answers the documented fallback` |
| A27 | A shortcut dispatches the same intent as its on-screen action          | US6.4, FR-011 | example | DONE | `example/test/presentation/shortcuts_test.dart::A27/U36 a tab shortcut dispatches its on-screen action` |

## Inner loop: unit behaviors

### `example/lib/src/presentation/storefront/` (SDUI)

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U1  | `contractId` is path-derived and stable across a reorder-free edit     | A1, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::U1 an edit to one slot leaves every contractId in place` |
| U2  | An unknown slot type yields the fallback node                          | A3, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A3/U2 an unknown slot degrades to the fallback` |
| U3  | Only the visible window builds for a long list                         | A4, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A4/U3 a 500-item promo grid builds only the visible window` |
| U4  | A one-node edit diffs exactly one node                                 | A1, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::U1 an edit to one slot leaves every contractId in place` |
| U5  | `contractId`s are unique within a tree                                 | A1, FR-001 | example | DONE | `example/test/presentation/storefront_sdui_test.dart::A1/U1/U5 one rendered node per slot with unique stable ids` |

### `example/lib/src/presentation/pdp/` (AsyncSlice)

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U6  | The five `AsyncSlice` variants map to distinct widgets                 | A7, FR-002 | example | DONE | `example/test/presentation/async_slice_view_test.dart::the five AsyncSlice variants map to distinct widgets` |
| U7  | `refreshing` keeps the previous data visible                          | A7, FR-002 | example | DONE | `example/test/presentation/async_slice_view_test.dart::refreshing keeps the previous data visible` |
| U8  | An out-of-stock variant exposes no add action                          | A5, FR-002 | example | DONE | `example/test/presentation/pdp_test.dart::A5/U8 an out-of-stock variant exposes no add action` |

### `example/lib/src/infrastructure/market/`

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U9  | The six demo rows resolve with their currency and direction            | A24, FR-010 | example | DONE | `example/test/infrastructure/market_table_test.dart::every demo market resolves to itself` |
| U10 | Every row of the 176-country table resolves a market                   | A24, FR-010 | example | PENDING | |
| U11 | An unsupported country answers the documented fallback                 | A26, FR-010 | example | DONE | `example/test/infrastructure/market_table_test.dart::an unsupported country answers the documented fallback` |
| U12 | Among the demo rows only `ar-AE` and `he-IL` are RTL                    | A25, FR-010 | example | DONE | `example/test/infrastructure/market_table_test.dart::among the demo markets only AE and IL are RTL` |
| U13 | An RTL money string keeps the currency adjacent to the amount          | A25, FR-010 | example | DONE | `example/test/presentation/rtl_currency_matrix_test.dart::every demo market formats in its own currency` |

### `example/lib/src/infrastructure/sync/` (outbox)

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U14 | A local write commits before its outbox entry is visible               | A9, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A9/U14 an offline toggle updates the store and queues the write` |
| U15 | The drain processes each digest once                                  | A10, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A10/U15 reconnect drains the queued write once and empties the outbox` |
| U16 | A conflict resolves local-wins and stores the merged value            | A11, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A11/U16 a conflict merges local-wins and stores the merged value` |
| U17 | A write for a deleted entity settles as a typed skip                  | FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::U17 a write for a deleted entity settles as a typed skip` |
| U18 | A restart after a crash mid-drain applies nothing twice               | A12, FR-003 | example | DONE | `example/test/application/sync_outbox_test.dart::A12/U18 a crash mid-drain applies nothing twice` |

### `example/lib/src/application/checkout/` (WAL)

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U19 | Each step is journaled pending then committed                          | A13, FR-004 | example | DONE | `example/test/infrastructure/storage/checkout_journal_replay_test.dart::U19 a step is journaled pending, then committed` |
| U20 | Recovery replays only pending records                                 | A13, FR-004 | example | DONE | `example/test/infrastructure/storage/checkout_journal_replay_test.dart::U20 recovery replays only pending records` |
| U21 | One idempotency key commits a step at most once                       | A13, FR-004 | example | DONE | `example/test/infrastructure/storage/checkout_journal_replay_test.dart::U21 a completed step is committed on replay, never run twice` |
| U22 | The 3DS step suspends until the webview verdict                       | A14, FR-005 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::U22 the 3DS step suspends until the webview verdict` |
| U23 | A cancelled checkout restores an unlockable cart                      | A17, FR-004 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A17 a cancelled checkout restores the cart and never resumes` |
| U24 | A gift card entitlement is claimed once                               | A15, FR-006 | example | DONE | `example/test/application/checkout/monetization_test.dart::A15 a gift card credits its value once` |
| U25 | The Plus gate locks without a subscription and unlocks with one       | A16, FR-007 | example | DONE | `example/test/application/checkout/monetization_test.dart::A16 the VIP promo is locked without a subscription` |
| U37 | A WAL fault at a step boundary resumes to exactly one order and one charge | A13, A14, FR-004 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A14 a fault after the 3DS effect charges once on resume` |
| U38 | A declined 3DS restores the cart and the checkout stays resumable      | A13, A17, FR-004 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A14c a declined 3DS restores the cart and stays resumable` |
| U39 | A finished checkout resumes without re-running a step                 | A13, FR-004 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart::A13b a finished checkout resumes without re-running a step` |
| U40 | The market switch flips the whole surface's direction                 | A25, FR-010 | example | DONE | `example/test/presentation/rtl_currency_matrix_test.dart::A25 the market switch flips the whole surface` |
| U41 | Every demo market formats its currency adjacent to the amount         | A25, FR-010 | example | DONE | `example/test/presentation/rtl_currency_matrix_test.dart::every demo market formats in its own currency` |

### `example/lib/src/application/routing/`

| id  | behavior                                                                | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U26 | A location parses into its route state                                 | A18, FR-008 | example | DONE | `example/test/routing/route_state_test.dart::a location parses into its route state` |
| U27 | Restore(parse(x)) round-trips the location                             | A18, FR-008 | example | DONE | `example/test/routing/route_state_test.dart::restore(parse(x)) round-trips the location` |
| U28 | An authorized guard passes                                           | A19, FR-008 | example | DONE | `example/test/routing/guards_test.dart::an authenticated shopper passes the checkout guard` |
| U29 | An unauthenticated guard redirects to login                            | A19, FR-008 | example | DONE | `example/test/routing/guards_test.dart::an unauthenticated shopper is redirected to login` |
| U30 | A non-admin guard refuses typed                                      | A20, FR-008 | example | DONE | `example/test/routing/guards_test.dart::a non-admin is refused without a redirect` |
| U31 | Tab stacks are isolated per tab                                       | A18, FR-008 | example | DONE | `example/test/routing/delegate_test.dart::A18/U31 each tab keeps its nested back stack` |
| U32 | A product deep link resolves to the PDP state                          | A21, FR-009 | example | DONE | `example/test/routing/route_mapper_test.dart::a known product link resolves to its route` |
| U33 | An unknown slug resolves to not-found, never a crash                  | FR-009 | example | DONE | `example/test/routing/route_mapper_test.dart::an unknown slug resolves to not-found` |
| U34 | A redirect cycle is capped and ends in the fallback                    | A23, FR-008 | example | DONE | `example/test/routing/guards_test.dart::a redirect cycle terminates in the documented fallback` |
| U35 | The share payload is the product URL                                  | A22, FR-009 | example | DONE | `example/test/routing/route_mapper_test.dart::the share payload is the product URL` |
| U36 | The shortcut intents equal the on-screen intents                       | A27, FR-011 | example | DONE | `example/test/presentation/shortcuts_test.dart::A27/U36 a tab shortcut dispatches its on-screen action` |

## Invariants and edge cases still to place

- A stale market event is ignored during a stream.
- RTL layout of the tab bar and money strings.
- The outbox retry storm is impossible for a deleted entity.

## Out of scope

- Real Vendure network integration (`zuraffa_vendure#35`).
- AI agent, OCR, WASM, TUI surfaces (ZC-005).
- Full X-Ray journey matrix and six-plane proofs (ZC-006).
- `pub.dev` release (ZC-007).

## Verification commands (from the stack profile)

- Single test: `flutter test {file} --plain-name "{name}"`
- One file: `flutter test {file}`
- Full suite: `flutter test`
- Coverage: `flutter test --coverage`
- Acceptance: `flutter test --tags acceptance --run-skipped {file}`
