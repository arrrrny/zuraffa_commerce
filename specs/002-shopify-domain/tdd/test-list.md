---
feature: 002-shopify-domain
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 22
planned_at: 969cfac
updated_at: 969cfac
suite_baseline: green
---

# Test List: ZC-002 Shopify-Like Domain + Generated Use Cases + Mock Vendure

## Outer loop: acceptance behaviors

One per acceptance scenario in `spec.md` (`USn.m` = user story n, scenario m).

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| A1  | Browsing a collection returns exactly its products in market money       | US1.1, FR-001, FR-005 | example | DONE | `example/test/acceptance/catalog_acceptance_test.dart` |
| A2  | Search returns the matching product; a no-match term returns empty       | US1.2, FR-009 | example | DONE | `example/test/acceptance/catalog_acceptance_test.dart` |
| A3  | `failure` state yields a typed AppFailure, never an uncaught exception   | US1.3, FR-013 | example | DONE | `example/test/acceptance/catalog_acceptance_test.dart` |
| A4  | `timeout` state resolves to a timeout failure within the budget          | US1.4, FR-013 | example | DONE | `example/test/acceptance/catalog_acceptance_test.dart` |
| A5  | PDP lists every variant with stock; out-of-stock listed but not addable   | US1.5, FR-001 | example | DONE | `example/test/presentation/pdp_test.dart` |
| A6  | Adding a variant creates one line at quantity 1; total equals its price   | US2.1, FR-002, FR-005 | example | DONE | `example/test/widget_test.dart` |
| A7  | Adding the same variant twice yields quantity 2, no duplicate line       | US2.2, FR-002 | example | DONE | `example/test/widget_test.dart` |
| A8  | Quantity 0 removes the line; a negative quantity is rejected typed       | US2.3, FR-002 | example | DONE | `example/test/application/cart_document_test.dart` |
| A9  | A valid promo discounts exactly once; re-apply is a no-op                | US2.4, FR-007, FR-008 | example | DONE | `example/test/application/cart_document_test.dart` |
| A10 | An invalid promo leaves the cart unchanged with a typed failure          | US2.5, FR-007 | example | DONE | `example/test/application/cart_document_test.dart` |
| A11 | A journaled cart mutation interrupted mid-flight recovers exactly once   | US2.6, FR-008 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart` |
| A12 | Beginning checkout snapshots the session and locks the cart              | US3.1, FR-002, FR-010 | example | DONE | `example/test/widget_test.dart` |
| A13 | Completing twice with one idempotency key yields exactly one order       | US3.2, FR-008, FR-010 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| A14 | A crash after payment resumes to exactly one completed order             | US3.3, FR-010 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| A15 | A return claim attaches to its order and appears in history              | US3.4, FR-002 | example | DONE | `example/test/widget_test.dart` |
| A16 | `cancelled` mid-checkout aborts typed and the cart is unlockable         | US3.5, FR-013 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| A17 | USD→TRY switch preserves cart lines and re-renders TRY                   | US4.1, FR-005, FR-006 | example | DONE | `example/test/widget_test.dart` |
| A18 | `ar-AE`/`he-IL` render RTL with the market currency                      | US4.2, FR-006 | example | DONE | `example/test/presentation/rtl_currency_matrix_test.dart` |
| A19 | Switching profile never exposes the other profile's rows                 | US4.3, FR-003, FR-006 | example | DONE | `example/test/infrastructure/storage/tenant_store_test.dart` |
| A20 | An offline wishlist toggle persists and drains through the outbox        | US4.4, FR-009 | example | DONE | `example/test/application/sync_outbox_test.dart` |
| A21 | A support message appears in the thread stream with sender and time      | US5.1, FR-010 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart` |
| A22 | A stock mutation updates the ops view without manual refresh             | US5.2, FR-009 | example | DONE | `example/test/widget_test.dart` |

## Inner loop: unit behaviors

### `lib/src/domain/entities/` (generated archetypes)

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U1  | `StoreProduct` equality keys on (sellerId, sku): same sku, different seller are distinct | FR-001 | example | DONE | `example/test/domain/store_product_identity_test.dart` |
| U2  | `ProductVariant` identity is (sellerId, sku, variantId)                     | FR-001 | example | DONE | `example/test/domain/product_variant_identity_test.dart` |
| U3  | `CartLine` identity is (cartId, variantKey)                                 | FR-002 | example | DONE | `example/test/domain/cart_line_identity_test.dart` |
| U4  | `CustomerProfile` identity is (tenantId, customerId)                        | FR-003 | example | DONE | `example/test/domain/customer_profile_identity_test.dart` |
| U5  | Every archetype round-trips its wire codec unchanged                       | FR-001..003 | characterization | BASELINE | `example/test/domain/wire_roundtrip_test.dart` |
| U6  | Malformed wire payloads yield `BoundaryErr`, never a throw                 | FR-017 | characterization | BASELINE | `example/test/domain/wire_roundtrip_test.dart` |
| U7  | Money fields are `ZfaMoney`; a raw double never enters a total             | FR-005 | characterization | BASELINE | `example/test/domain/money_field_test.dart` |
| U8  | Every command intent declares `replaySafe`                                | FR-007 | characterization | BASELINE | `example/test/domain/intent_replay_safe_test.dart` |

### `lib/src/domain/intents/`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U9  | Replaying an applied intent is a no-op (digest match)                     | FR-008 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart` |
| U10 | A failed intent leaves the store unchanged                                 | FR-008 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart` |

### `example/lib/src/application/catalog/`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U11 | Browse returns only the collection's products                             | FR-009 | example | DONE | `example/test/application/catalog_query_test.dart` |
| U12 | Browse with an unknown collection returns empty, not an error             | FR-009 | example | DONE | `example/test/application/catalog_query_test.dart` |
| U13 | Search with an exact term returns one; no match returns empty             | FR-009 | example | DONE | `example/test/application/catalog_query_test.dart` |
| U14 | `bySlug` returns the product, or null for an unknown slug                 | FR-009 | example | DONE | `example/test/application/catalog_query_test.dart` |
| U15 | `bySlug` is case-sensitive (boundary pinned both ways)                    | FR-009 | example | DONE | `example/test/application/catalog_query_test.dart` |

### `example/lib/src/application/cart/`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U16 | Add creates a line at quantity 1                                          | FR-002 | example | DONE | `example/test/application/cart_document_test.dart` |
| U17 | Add of the same variant increments quantity                               | FR-002 | example | DONE | `example/test/application/cart_document_test.dart` |
| U18 | Quantity 0 removes the line                                              | FR-002 | example | DONE | `example/test/application/cart_document_test.dart` |
| U19 | A negative quantity is a typed rejection                                 | FR-002 | example | DONE | `example/test/application/cart_document_test.dart` |
| U20 | A valid promo applies exactly once                                       | FR-007 | example | DONE | `example/test/application/cart_document_test.dart` |
| U21 | An invalid promo is typed and leaves the cart unchanged                  | FR-007 | example | DONE | `example/test/application/cart_document_test.dart` |
| U22 | Cart total equals the sum of its lines in the market currency            | FR-005 | example | DONE | `example/test/application/cart_document_test.dart` |
| U23 | A line whose variant disappeared degrades to unavailable, no crash       | FR-001 | example | DONE | `example/test/application/cart_document_test.dart` |

### `example/lib/src/application/checkout/`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U24 | Begin locks the cart                                                    | FR-010 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| U25 | Beginning twice is idempotent on the session                             | FR-008 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| U26 | Completing twice with one key yields one order                           | FR-008 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| U27 | Completing with a different key is a typed conflict                      | FR-008 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| U28 | Crash-resume between steps completes exactly once                        | FR-010 | example | DONE | `example/test/application/checkout/checkout_flow_test.dart` |
| U29 | A cancelled checkout restores an unlockable cart                         | FR-013 | example | DONE | `example/test/widget/checkout_widget_test.dart` |
| U30 | A return claim attaches to its order                                    | FR-002 | example | DONE | `example/test/widget_test.dart` |

### `example/lib/src/application/market/`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U31 | Market switch preserves cart lines and quantities                        | FR-006 | example | DONE | `example/test/widget_test.dart` |
| U32 | `ar`/`he` markets are RTL, others LTR                                    | FR-006 | example | DONE | `example/test/presentation/rtl_currency_matrix_test.dart` |
| U33 | JPY formats with zero decimals (boundary of the minor-unit rule)         | FR-005 | example | DONE | `example/test/presentation/money_format_test.dart` |
| U34 | A tenant-scoped query without a tenant fails closed                      | FR-006 | example | DONE | `example/test/infrastructure/storage/tenant_store_test.dart` |
| U35 | Profile switch hides the other tenant's rows                             | FR-003 | example | DONE | `example/test/infrastructure/storage/tenant_store_test.dart` |
| U36 | An offline wishlist toggle persists and drains on reconnect              | FR-009 | example | DONE | `example/test/application/sync_outbox_test.dart` |

### `example/lib/src/application/ops/`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U37 | A support message appears in the stream with sender and timestamp        | FR-010 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart` |
| U38 | A scenario flip mid-stream terminates the stream typed, never hangs      | FR-013 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart` |
| U39 | A stock mutation is reflected in the ops query                           | FR-009 | example | DONE | `example/test/widget_test.dart` |

## Invariants and edge cases still to place

- A response arriving under a stale market must not be applied.
- Composite collision: same SKU, different seller coexists; same pair is one record.
- Empty catalog renders empty results, not failures.

## Out of scope

- Real Vendure network integration and SDL alignment (`zuraffa_vendure#35`).
- AI agent, OCR, WASM and TUI surfaces (ZC-005).
- Full X-Ray journey matrix and six-plane proofs (ZC-006).
- `pub.dev` release (ZC-007).

## Verification commands (from the stack profile)

- Single test: `flutter test {file} --plain-name "{name}"`
- One file: `flutter test {file}`
- Full suite: `flutter test`
- Coverage: `flutter test --coverage`
- Acceptance: `flutter test --tags acceptance --run-skipped {file}`
