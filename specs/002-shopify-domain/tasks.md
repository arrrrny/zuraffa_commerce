# Tasks: ZC-002 Shopify-Like Domain + 100% Generated Use Cases + Mock Vendure

**Input**: Design documents from `/specs/002-shopify-domain/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/domain-api.md, quickstart.md

**Tests**: REQUIRED. The constitution mandates 100% TDD; every behavior task is preceded by its failing test (red), then the smallest implementation (green), then refactor.

**Organization**: Tasks are grouped by user story so each story is independently implementable and testable. All generated artifacts come from `zorphy`/`zfa`; hand-written files are limited to widgets, fixtures and tests.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1–US5
- Every task names the exact file path it touches

---

## Phase 1: Setup (Domain Generation)

**Purpose**: Generate every archetype, intent and enum via the CLI.

- [X] T001 [U1] [U2] Generate catalog archetypes with `zorphy create` (identities per data-model.md): `Collection(collectionId)`, `StoreProduct(sellerId,sku)` + `handle`, `ProductVariant(sellerId,sku,variantId)`, `InventoryItem(warehouseId,sku)`, `ProductReview(productKey,reviewId)`, `StorefrontPage(slug)` under `example/lib/src/domain/entities/`
- [X] T002 [U3] Generate cart/checkout archetypes: `Cart(cartId)`, `CartLine(cartId,variantKey)`, `PromotionRule(promoCode)`, `CheckoutSession(checkoutId)`, `Order(orderId)`, `ReturnClaim(orderId,claimId)` under `example/lib/src/domain/entities/`
- [X] T003 [U4] Generate customer/ops archetypes: `CustomerProfile(tenantId,customerId)`, `SupportMessage(threadId,messageId)` under `example/lib/src/domain/entities/`
- [X] T004 [U8] Generate the ten `@ZorphyIntent(replaySafe: true)` commands with `zorphy create --archetype intent --replay-safe` under `example/lib/src/domain/intents/`
- [X] T005 [U5] Run `zorphy build` and confirm every archetype has a colocated `.zorphy.dart` part and `zfa doctor` reports clean
- [X] T006 Export the generated domain through `example/lib/src/domain/domain.dart` and pin the additions with the example's domain tests

**Checkpoint**: `zfa doctor` clean; no hand-written entity exists.

---

## Phase 2: Foundational (Blocking Prerequisites)

**⚠️ CRITICAL**: No user story work begins until this phase is complete.

- [ ] T007 [U7] Wire the example store: `ZfaPersistenceDescriptor` for the example app and `ZfaStoreAdapter` registration for every generated descriptor in `example/lib/src/infrastructure/store/`
- [ ] T008 Build the seeded fake Vendure catalog (≥2 sellers; USD, EUR, GBP, TRY, JPY, AED) in `example/lib/src/infrastructure/vendure/fake_catalog.dart`
- [ ] T009 Drive the five `CommerceScenarioState` values from one policy object in `example/lib/src/infrastructure/vendure/scenario_driver.dart`
- [ ] T010 Create shared fixtures: market samples (six currencies, `ar`/`he` RTL), product/cart factories in `test/support/commerce_fixtures.dart`
- [X] T011 [U5] [U6] Register the `ZfaBoundaryFuzzRunner` harness for every generated `fromWire` in `test/domain/wire_boundary_fuzz_test.dart`

**Checkpoint**: store + transport + fixtures ready; user stories can begin.

---

## Phase 3: User Story 1 - Catalog browse and search (Priority: P1) 🎯 MVP

**Goal**: Shopper browses collections, searches, and opens a product detail; reads are store-first.

**Independent Test**: Seed the catalog, then exercise browse/search/detail through generated use cases in all five states.

### Tests for User Story 1 (REQUIRED)

- [ ] T012 [P] [US1] [A1] [U11] [U12] Red test: collection browse returns exactly that collection's products with market-formatted money in `example/test/application/catalog_browse_test.dart`
- [ ] T013 [P] [US1] [A2] [U13] [U14] [U15] Red test: search matches one product and a no-match term returns an empty result, never an error, in `example/test/application/catalog_search_test.dart`
- [X] T014 [P] [US1] [A3] Red test: `failure` state yields a typed `AppFailure`, never an uncaught exception, in `example/test/infrastructure/scenario_states_test.dart`
- [X] T015 [P] [US1] [A4] Red test: `timeout` state resolves to a timeout failure within the budget in `example/test/infrastructure/scenario_states_test.dart`
- [ ] T016 [P] [US1] [A5] [U23] Red test: PDP lists every variant with stock badges and out-of-stock variants are listed but not addable in `example/test/presentation/pdp_test.dart`

### Implementation for User Story 1

- [ ] T017 [US1] [U11] [U12] Generate `CollectionRepository` and `StoreProductRepository` over `ZfaStoreAdapter<T>` with indexes by category, brand, slug, isWishlisted via `zfa make --store`
- [ ] T018 [US1] [U13] [U14] [U15] Generate browse/search/bySlug `ZfaUseCase`s via `zfa make --spec` and keep them in `example/lib/src/application/catalog/`
- [X] T019 [US1] [A1] Generate the catalog controller via `zfa make` and wire it in `example/lib/src/presentation/catalog/`
- [X] T020 [US1] [A5] Build catalog + PDP widgets with deterministic `contractId`s in `example/lib/src/presentation/catalog/`

**Checkpoint**: US1 green in isolation (MVP).

---

## Phase 4: User Story 2 - Cart and promotions (Priority: P1)

**Goal**: Shopper adds/updates/removes lines and applies promos; writes are journaled and idempotent.

**Independent Test**: Drive the cart intents against the seeded transport and assert the cart document plus replay idempotence.

### Tests for User Story 2 (REQUIRED)

- [ ] T021 [P] [US2] [A6] [U16] Red test: adding a variant creates one line at quantity 1 and the total equals its price in `example/test/application/cart_test.dart`
- [ ] T022 [P] [US2] [A7] [U17] Red test: adding the same variant twice yields quantity 2, never a duplicate line, in `example/test/application/cart_test.dart`
- [ ] T023 [P] [US2] [A8] [U18] [U19] Red test: setting quantity 0 removes the line; a negative quantity is rejected typed, in `example/test/application/cart_test.dart`
- [ ] T024 [P] [US2] [A9] [U20] [U22] Red test: a valid promo discounts exactly once and re-applying is a no-op in `example/test/application/promo_test.dart`
- [ ] T025 [P] [US2] [A10] [U21] Red test: an invalid promo leaves the cart unchanged and names the code in a typed failure in `example/test/application/promo_test.dart`
- [ ] T026 [P] [US2] [A11] [U9] [U10] Red test: a journaled cart mutation interrupted before completion recovers exactly once in `example/test/application/cart_recovery_test.dart`

### Implementation for User Story 2

- [ ] T027 [US2] [U16] [U17] [U18] [U19] Generate `CartRepository` and `CartLineRepository` (composite key `cartId,variantKey`) via `zfa make --store --sync`
- [ ] T028 [US2] [U20] [U21] Generate `AddToCartIntent`/`ApplyPromoIntent` dispatch use cases via `zfa make` in `example/lib/src/application/cart/`
- [ ] T029 [US2] [A6] Generate the cart controller via `zfa make` and build cart widgets in `example/lib/src/presentation/cart/`

**Checkpoint**: US1 and US2 both work independently.

---

## Phase 5: User Story 3 - Durable checkout (Priority: P1)

**Goal**: Multi-step checkout is resumable and exactly-once.

**Independent Test**: Run checkout with injected faults between every pair of steps and assert one order and one charge.

### Tests for User Story 3 (REQUIRED)

- [ ] T030 [P] [US3] [A12] [U24] [U25] Red test: beginning checkout snapshots the session and locks the cart in `example/test/application/checkout_test.dart`
- [ ] T031 [P] [US3] [A13] [U26] [U27] Red test: completing twice with one idempotency key yields exactly one order in `example/test/application/checkout_test.dart`
- [ ] T032 [P] [US3] [A14] [U28] Red test: a crash after payment authorization resumes to exactly one completed order in `example/test/application/checkout_durable_test.dart`
- [ ] T033 [P] [US3] [A15] [U30] Red test: a return claim attaches to its order and appears in history in `example/test/application/return_claim_test.dart`
- [ ] T034 [P] [US3] [A16] [U29] Red test: `cancelled` mid-checkout aborts typed and restores the cart as unlockable in `example/test/application/checkout_test.dart`

### Implementation for User Story 3

- [ ] T035 [US3] [U24] [U26] Generate `CheckoutSessionRepository`, `OrderRepository`, `ReturnClaimRepository` via `zfa make --store --persistence sqlite`
- [ ] T036 [US3] [U28] Generate the durable checkout use case (`ZfaDurableUseCase` with `ZfaTaskRunner` + `ZfaMemo`) via `zfa make`
- [ ] T037 [US3] [A12] Generate checkout + claim controllers and build the checkout widgets in `example/lib/src/presentation/checkout/`

**Checkpoint**: Money path proven exactly-once.

---

## Phase 6: User Story 4 - Market and profile switching (Priority: P2)

**Goal**: Six markets, RTL, tenant isolation, offline wishlist.

**Independent Test**: Switch all six markets and two profiles; assert survival, formatting, direction and isolation.

### Tests for User Story 4 (REQUIRED)

- [ ] T038 [P] [US4] [A17] [U31] Red test: switching USD→TRY keeps cart lines/quantities and re-renders TRY in `example/test/presentation/market_switch_test.dart`
- [ ] T039 [P] [US4] [A18] [U32] [U33] Red test: `ar-AE`/`he-IL` render RTL with the market currency in `example/test/presentation/market_switch_test.dart`
- [ ] T040 [P] [US4] [A19] [U34] [U35] Red test: switching profile never exposes the other profile's orders/cart in `example/test/application/profile_isolation_test.dart`
- [ ] T041 [P] [US4] [A20] [U36] Red test: an offline wishlist toggle persists and drains through the outbox on reconnect in `example/test/application/wishlist_sync_test.dart`

### Implementation for User Story 4

- [ ] T042 [US4] [U31] [U32] Generate `SwitchMarketIntent`/`SwitchProfileIntent` dispatch use cases and wire `ZfaMarketScope` in `example/lib/src/application/market/`
- [ ] T043 [US4] [U36] Configure the wishlist `ZfaSyncOutbox` + sync worker drain policy in `example/lib/src/infrastructure/sync/`
- [ ] T044 [US4] [A17] Build the market/profile switcher widgets in `example/lib/src/presentation/market/`

**Checkpoint**: Multi-market and multi-tenant behavior proven.

---

## Phase 7: User Story 5 - Support and ops (Priority: P2)

**Goal**: Buyer↔support stream; merchant ops views.

**Independent Test**: Send a support message and observe it in the thread stream; mutate stock and observe the ops view.

### Tests for User Story 5 (REQUIRED)

- [ ] T045 [P] [US5] [A21] [U37] Red message: a sent support message appears in the thread stream with sender and timestamp in `example/test/application/support_chat_test.dart`
- [ ] T046 [P] [US5] [A22] [U39] Red message: a stock mutation updates the inventory view without manual refresh in `example/test/presentation/ops_dashboard_test.dart`
- [ ] T047 [P] [US5] [U38] Red message: a scenario flip mid-stream terminates the stream typed, never hangs, in `example/test/application/support_chat_test.dart`

### Implementation for User Story 5

- [ ] T048 [US5] [U37] [U38] Generate the `SupportMessage` stream use case (`ZfaStreamUseCase`) via `zfa make`
- [ ] T049 [US5] [U39] Generate ops queries and the dashboard controller via `zfa make` in `example/lib/src/application/ops/`
- [ ] T050 [US5] [A21] Build support chat and ops widgets in `example/lib/src/presentation/support/`

**Checkpoint**: All five stories independently functional.

---

## Phase 8: Polish & Cross-Cutting Concerns

- [ ] T051 Boundary fuzz proof green: malformed payloads yield `BoundaryErr`, never a throw (`test/domain/wire_boundary_fuzz_test.dart`)
- [ ] T052 Tenant fail-closed proof: an unscoped tenant query is a typed failure (`example/test/application/profile_isolation_test.dart`)
- [ ] T053 Run `zfa tdd verify` and record the red-green evidence in `specs/002-shopify-domain/tdd/cycle-log.md`
- [ ] T054 Reach 100% line coverage and 100% mutation kill rate on hand-written surfaces
- [ ] T055 Run the quickstart.md matrix end-to-end (six currencies including JPY zero-decimal)
- [ ] T056 `dart format --set-exit-if-changed` + `dart analyze --fatal-infos` clean across `lib test example`
- [ ] T057 Open the stacked PR once ZC-001 merges and hand it to the pool

---

## Dependencies & Execution Order

- Setup (Phase 1) → Foundational (Phase 2) → US1 → US2 → US3 (all P1, in that order because US3 consumes the cart) → US4 → US5 → Polish.
- US4 and US5 depend on US1–US3 for entities but are independently testable.
- Within a story: red test → generated model/repository → use case → controller → widget.

### Parallel Opportunities

- T001–T004 generation groups run sequentially (same build), but T012–T016, T021–T026, T030–T034, T038–T041 and T045–T047 are each parallel within their story.
- Fixture work (T010) parallels the domain generation once the archetypes build.

---

## Implementation Strategy

### MVP First

1. Setup + Foundational.
2. US1 (catalog) → validate independently.
3. US2 (cart) → US3 (checkout) → US4 → US5.
4. Polish gates, then the stacked PR.

---

## Notes

- Never hand-edit `*.zorphy.dart` or generated `.zfa.dart` output.
- Every money field is `ZfaMoney`; every tenant query fails closed.
- Commit after each green cycle; keep the TDD cycle log current.
- [ ] T058 [U9] [U10] Red test: replaying an applied intent is a no-op and a failed intent leaves the store unchanged in `example/test/application/intent_replay_test.dart`

---

## Phase 9: TDD remediation

**The feature is not done until the blocking findings are cleared.** (Verdict: FAIL - see `tdd/verification.md`.)

- [ ] T059 [HIGH] Write the US1 acceptance tests A1-A5 through the public surfaces (collection browse in market money, search with a no-match empty result, typed failure and timeout states, PDP variant stock) in `example/test/acceptance/catalog_acceptance_test.dart`
- [ ] T060 [HIGH] Write the US2/US3 acceptance tests A6-A16 (cart idempotence, promo once, invalid promo, WAL recovery, checkout lock, double-complete, crash resume, return claim, cancelled restore) in `example/test/acceptance/cart_checkout_acceptance_test.dart`
- [ ] T061 [HIGH] Write the US4/US5 acceptance tests A17-A22 (market switch survival, RTL, tenant isolation, wishlist outbox, support stream, ops stock) in `example/test/acceptance/market_ops_acceptance_test.dart`
- [X] T062 [MED] Add U7: a money-bearing field rejects a raw double at the boundary in `example/test/domain/money_field_test.dart`
- [ ] T063 [MED] Convert the U5/U6/U8 test-after pins to red-first cycles where a red is honestly possible, or record the accepted deviation per behavior in `specs/002-shopify-domain/tdd/cycle-log.md`
- [ ] T064 [MED] Re-run `/skill:speckit-tdd-verify` after T059-T063 and require a non-FAIL verdict

## TDD remediation

- [ ] Remediate finding 1 (HIGH): A1 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 2 (HIGH): A1 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A1: browsing a collection returns exactly its products
- [ ] Remediate finding 3 (HIGH): A2 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 4 (HIGH): A2 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A2: a no-match search returns an empty result, never an error
- [ ] Remediate finding 5 (HIGH): A3 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 6 (HIGH): A3 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A3: the failure state is a typed failure, not a crash
- [ ] Remediate finding 7 (HIGH): A4 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 8 (HIGH): A4 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A4: the timeout state resolves to a timeout failure
- [ ] Remediate finding 9 (HIGH): A5 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 10 (HIGH): A5 traces to a missing test — see example/test/widget_test.dart::the product detail lists variants with stock badges
- [ ] Remediate finding 11 (HIGH): A6 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 12 (HIGH): A6 traces to a missing test — see example/test/widget_test.dart::adding a product twice yields quantity 2 and the doubled total
- [ ] Remediate finding 13 (HIGH): A7 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 14 (HIGH): A7 traces to a missing test — see example/test/widget_test.dart::adding a product twice yields quantity 2 and the doubled total
- [ ] Remediate finding 15 (HIGH): A12 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 16 (HIGH): A12 traces to a missing test — see example/test/widget_test.dart::checkout creates exactly one order and clears the cart
- [ ] Remediate finding 17 (HIGH): A17 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 18 (HIGH): A17 traces to a missing test — see example/test/widget_test.dart::the market switch preserves cart lines and re-prices them in TRY
- [ ] Remediate finding 19 (HIGH): U1 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 20 (HIGH): U1 traces to a missing test — see test/domain/store_product_identity_test.dart::StoreProduct equality keys on (sellerId, sku)
- [ ] Remediate finding 21 (HIGH): U2 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 22 (HIGH): U2 traces to a missing test — see test/domain/product_variant_identity_test.dart::ProductVariant equality keys on (sellerId, sku, variantId)
- [ ] Remediate finding 23 (HIGH): U3 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 24 (HIGH): U3 traces to a missing test — see test/domain/cart_line_identity_test.dart::CartLine equality keys on (cartId, variantKey)
- [ ] Remediate finding 25 (HIGH): U4 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 26 (HIGH): U4 traces to a missing test — see test/domain/customer_profile_identity_test.dart::CustomerProfile equality keys on (tenantId, customerId)
- [ ] Remediate finding 27 (HIGH): U5 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 28 (HIGH): U5 traces to a missing test — see test/domain/wire_roundtrip_test.dart::every archetype round-trips its wire codec unchanged
- [ ] Remediate finding 29 (HIGH): U6 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 30 (HIGH): U6 traces to a missing test — see test/domain/wire_roundtrip_test.dart::malformed wire payloads yield BoundaryErr, never a throw
- [ ] Remediate finding 31 (HIGH): U7 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 32 (HIGH): U7 traces to a missing test — see example/test/domain/money_field_test.dart::a raw double in a money field is a typed boundary error
- [ ] Remediate finding 33 (HIGH): U8 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 34 (HIGH): U8 traces to a missing test — see test/domain/intent_replay_safe_test.dart::every command intent declares replaySafe
- [ ] Remediate finding 35 (MED): A1 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 36 (MED): A2 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 37 (MED): A3 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 38 (MED): A4 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 39 (MED): A5 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 40 (MED): A6 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 41 (MED): A7 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 42 (MED): A8 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 43 (MED): A9 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 44 (MED): A10 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 45 (MED): A11 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 46 (MED): A12 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 47 (MED): A13 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 48 (MED): A14 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 49 (MED): A15 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 50 (MED): A16 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 51 (MED): A17 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 52 (MED): A18 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 53 (MED): A19 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 54 (MED): A20 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 55 (MED): A21 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 56 (MED): A22 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 57 (MED): U1 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 58 (MED): U2 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 59 (MED): U3 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 60 (MED): U4 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 61 (MED): U5 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 62 (MED): U6 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 63 (MED): U7 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 64 (MED): U8 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 65 (MED): U9 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 66 (MED): U10 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 67 (MED): U11 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 68 (MED): U12 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 69 (MED): U13 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 70 (MED): U14 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 71 (MED): U15 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 72 (MED): U16 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 73 (MED): U17 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 74 (MED): U18 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 75 (MED): U19 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 76 (MED): U20 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 77 (MED): U21 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 78 (MED): U22 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 79 (MED): U23 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 80 (MED): U24 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 81 (MED): U25 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 82 (MED): U26 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 83 (MED): U27 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 84 (MED): U28 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 85 (MED): U29 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 86 (MED): U30 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 87 (MED): U31 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 88 (MED): U32 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 89 (MED): U33 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 90 (MED): U34 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 91 (MED): U35 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 92 (MED): U36 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 93 (MED): U37 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 94 (MED): U38 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 95 (MED): U39 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md

## TDD remediation

- [ ] Remediate finding 1 (HIGH): A1 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 2 (HIGH): A1 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A1: browsing a collection returns exactly its products
- [ ] Remediate finding 3 (HIGH): A2 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 4 (HIGH): A2 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A2: a no-match search returns an empty result, never an error
- [ ] Remediate finding 5 (HIGH): A3 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 6 (HIGH): A3 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A3: the failure state is a typed failure, not a crash
- [ ] Remediate finding 7 (HIGH): A4 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 8 (HIGH): A4 traces to a missing test — see example/test/acceptance/catalog_acceptance_test.dart::A4: the timeout state resolves to a timeout failure
- [ ] Remediate finding 9 (HIGH): A5 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 10 (HIGH): A5 traces to a missing test — see example/test/widget_test.dart::the product detail lists variants with stock badges
- [ ] Remediate finding 11 (HIGH): A6 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 12 (HIGH): A6 traces to a missing test — see example/test/widget_test.dart::adding a product twice yields quantity 2 and the doubled total
- [ ] Remediate finding 13 (HIGH): A7 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 14 (HIGH): A7 traces to a missing test — see example/test/widget_test.dart::adding a product twice yields quantity 2 and the doubled total
- [ ] Remediate finding 15 (HIGH): A12 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 16 (HIGH): A12 traces to a missing test — see example/test/widget_test.dart::checkout creates exactly one order and clears the cart
- [ ] Remediate finding 17 (HIGH): A17 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 18 (HIGH): A17 traces to a missing test — see example/test/widget_test.dart::the market switch preserves cart lines and re-prices them in TRY
- [ ] Remediate finding 19 (HIGH): U1 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 20 (HIGH): U1 traces to a missing test — see test/domain/store_product_identity_test.dart::StoreProduct equality keys on (sellerId, sku)
- [ ] Remediate finding 21 (HIGH): U2 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 22 (HIGH): U2 traces to a missing test — see test/domain/product_variant_identity_test.dart::ProductVariant equality keys on (sellerId, sku, variantId)
- [ ] Remediate finding 23 (HIGH): U3 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 24 (HIGH): U3 traces to a missing test — see test/domain/cart_line_identity_test.dart::CartLine equality keys on (cartId, variantKey)
- [ ] Remediate finding 25 (HIGH): U4 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 26 (HIGH): U4 traces to a missing test — see test/domain/customer_profile_identity_test.dart::CustomerProfile equality keys on (tenantId, customerId)
- [ ] Remediate finding 27 (HIGH): U5 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 28 (HIGH): U5 traces to a missing test — see test/domain/wire_roundtrip_test.dart::every archetype round-trips its wire codec unchanged
- [ ] Remediate finding 29 (HIGH): U6 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 30 (HIGH): U6 traces to a missing test — see test/domain/wire_roundtrip_test.dart::malformed wire payloads yield BoundaryErr, never a throw
- [ ] Remediate finding 31 (HIGH): U7 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 32 (HIGH): U7 traces to a missing test — see example/test/domain/money_field_test.dart::a raw double in a money field is a typed boundary error
- [ ] Remediate finding 33 (HIGH): U8 is DONE with no red-phase entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 34 (HIGH): U8 traces to a missing test — see test/domain/intent_replay_safe_test.dart::every command intent declares replaySafe
- [ ] Remediate finding 35 (MED): A1 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 36 (MED): A2 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 37 (MED): A3 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 38 (MED): A4 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 39 (MED): A5 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 40 (MED): A6 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 41 (MED): A7 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 42 (MED): A8 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 43 (MED): A9 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 44 (MED): A10 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 45 (MED): A11 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 46 (MED): A12 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 47 (MED): A13 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 48 (MED): A14 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 49 (MED): A15 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 50 (MED): A16 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 51 (MED): A17 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 52 (MED): A18 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 53 (MED): A19 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 54 (MED): A20 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 55 (MED): A21 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 56 (MED): A22 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 57 (MED): U1 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 58 (MED): U2 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 59 (MED): U3 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 60 (MED): U4 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 61 (MED): U5 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 62 (MED): U6 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 63 (MED): U7 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 64 (MED): U8 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 65 (MED): U9 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 66 (MED): U10 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 67 (MED): U11 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 68 (MED): U12 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 69 (MED): U13 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 70 (MED): U14 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 71 (MED): U15 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 72 (MED): U16 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 73 (MED): U17 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 74 (MED): U18 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 75 (MED): U19 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 76 (MED): U20 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 77 (MED): U21 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 78 (MED): U22 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 79 (MED): U23 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 80 (MED): U24 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 81 (MED): U25 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 82 (MED): U26 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 83 (MED): U27 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 84 (MED): U28 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 85 (MED): U29 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 86 (MED): U30 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 87 (MED): U31 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 88 (MED): U32 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 89 (MED): U33 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 90 (MED): U34 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 91 (MED): U35 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 92 (MED): U36 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 93 (MED): U37 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 94 (MED): U38 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
- [ ] Remediate finding 95 (MED): U39 has no cycle-log entry — see /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md
