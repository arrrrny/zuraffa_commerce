# Tasks: ZC-003 Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL

**Input**: Design documents from `/specs/003-storefront-routing/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ui-routing-api.md, quickstart.md

**Tests**: REQUIRED. The constitution mandates 100% TDD; every behavior task is preceded by its failing test.

**Organization**: Tasks are grouped by user story. Generated artifacts come from `zfa`/`zorphy`; hand-written files are widgets, fixtures and tests.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1–US6
- Every task names the exact file path it touches

---

## Phase 1: Setup (Shared Infrastructure)

- [ ] T001 [U10] Add the 003 market table (176 rows + documented fallback) in `example/lib/src/infrastructure/market/market_table.dart`
- [ ] T002 Add the SDUI document loader and slot registry in `example/lib/src/infrastructure/sdui/slot_registry.dart`
- [ ] T003 Register the new modules (webview, purchase, subscriptions, intents) in `ZuraffaCommerceBundle`'s child list in `lib/src/bundle/zuraffa_commerce_bundle.dart`
- [ ] T004 Add shared fixtures: `UiScreenDocument` samples, market matrix samples and route samples in `example/test/support/zc003_fixtures.dart`
- [ ] T005 Run `zfa doctor` and confirm the tree stays generated-only

---

## Phase 2: Foundational (Blocking Prerequisites)

**⚠️ CRITICAL**: No story work begins until this phase is complete.

- [ ] T006 [U26] Generate the route table and guards skeleton with `zfa make route` in `example/lib/src/application/routing/`
- [ ] T007 [U19] Wire the WAL journal + supervisor + idempotency store into the example store in `example/lib/src/infrastructure/store/wal.dart`
- [ ] T008 [U14] [U15] Wire the sync outbox + worker into the example store in `example/lib/src/infrastructure/sync/outbox.dart`
- [ ] T009 [U9] [U10] [U13] Create the `ZfaMarketScope` matrix harness (all 176 rows resolvable) in `example/test/support/market_harness.dart`
- [ ] T010 Create the X-Ray tree/diff helper for 003 screens in `example/test/support/sdui_harness.dart`

**Checkpoint**: routing, WAL, outbox and harnesses exist; stories can begin.

---

## Phase 3: User Story 1 - SDUI storefront (Priority: P1) 🎯 MVP

**Goal**: A `UiScreenDocument` renders deterministically with stable contract ids and virtualized grids.

**Independent Test**: Render a fixed document twice, diff after one node edit, and render an unknown slot type.

### Tests for User Story 1 (REQUIRED)

- [ ] T011 [P] [US1] [A1] [U1] [U5] Red test: one tree node per declared slot with stable `contractId` in `example/test/presentation/sdui_render_test.dart`
- [ ] T012 [P] [US1] [A2] Red test: two renders of one document are identical in `example/test/presentation/sdui_render_test.dart`
- [ ] T013 [P] [US1] [A3] [U2] Red test: an unknown slot type degrades to the fallback and the rest renders in `example/test/presentation/sdui_fallback_test.dart`
- [ ] T014 [P] [US1] [A4] [U3] Red test: a 500-item grid builds only the visible window in `example/test/presentation/sdui_virtualization_test.dart`
- [ ] T015 [P] [US1] [A1] [U4] Red test: editing one node diffs exactly that node in `example/test/presentation/sdui_diff_test.dart`

### Implementation for User Story 1

- [ ] T016 [US1] Generate the storefront controller via `zfa make` in `example/lib/src/presentation/storefront/`
- [ ] T017 [US1] Build the slot renderer widgets (hero carousel, flash collection, promo grid) in `example/lib/src/presentation/storefront/`
- [ ] T018 [US1] Wire `renderDocument` with the registry in `example/lib/src/presentation/storefront/storefront_screen.dart`

**Checkpoint**: US1 green in isolation (MVP).

---

## Phase 4: User Story 2 - Rich PDP (Priority: P1)

**Goal**: Five async states, variant swatches, stock badges, markdown guides.

**Independent Test**: Render each `AsyncSlice` state and assert its surface.

### Tests for User Story 2 (REQUIRED)

- [ ] T019 [P] [US2] [A5] [U8] Red test: every variant is a swatch with a stock badge; out-of-stock is not addable in `example/test/presentation/pdp_states_test.dart`
- [ ] T020 [P] [US2] [A6] Red test: markdown size guide blocks appear in the tree in `example/test/presentation/pdp_markdown_test.dart`
- [ ] T021 [P] [US2] [A7] [U6] [U7] Red test: idle/loading/ready/error/refreshing each have a distinct surface in `example/test/presentation/pdp_states_test.dart`
- [ ] T022 [P] [US2] [A8] Red test: a market change re-renders the price without refetching in `example/test/presentation/pdp_market_test.dart`

### Implementation for User Story 2

- [ ] T023 [US2] Generate the PDP controller via `zfa make` in `example/lib/src/presentation/pdp/`
- [ ] T024 [US2] Build the `AsyncSliceBuilder` PDP sections and markdown guide widgets in `example/lib/src/presentation/pdp/`

**Checkpoint**: US1 and US2 both work independently.

---

## Phase 5: User Story 3 - Offline-first sync (Priority: P2)

**Goal**: Wishlist/filter writes are local-first, drained exactly once, merged local-wins.

### Tests for User Story 3 (REQUIRED)

- [ ] T025 [P] [US3] [A9] [U14] Red test: an offline toggle updates the store and queues the write in `example/test/application/sync_outbox_test.dart`
- [ ] T026 [P] [US3] [A10] [U15] Red test: reconnect drains once and empties the outbox in `example/test/application/sync_outbox_test.dart`
- [ ] T027 [P] [US3] [A11] [U16] Red test: a conflict merges local-wins and stores the merged value in `example/test/application/sync_conflict_test.dart`
- [ ] T028 [P] [US3] [A12] [U18] Red test: a crash mid-drain applies nothing twice in `example/test/application/sync_recovery_test.dart`

### Implementation for User Story 3

- [ ] T029 [US3] Generate the wishlist/filter use cases with outbox wrapping via `zfa make --sync`
- [ ] T030 [US3] Build the connectivity banner and retry action in `example/lib/src/presentation/sync/`

**Checkpoint**: Offline story proven.

---

## Phase 6: User Story 4 - WAL checkout (Priority: P1)

**Goal**: Journaled, idempotent checkout with 3DS, gift cards and VIP gating.

### Tests for User Story 4 (REQUIRED)

- [ ] T031 [P] [US4] [A13] [U19] [U20] [U21] Red test: every step is journaled and resumable in `example/test/application/checkout_wal_test.dart`
- [ ] T032 [P] [US4] [A14] [U22] Red test: the 3DS webview verdict confirms the payment once in `example/test/application/checkout_3ds_test.dart`
- [ ] T033 [P] [US4] [A15] [U24] Red test: a gift card redeems its entitlement exactly once in `example/test/application/gift_card_test.dart`
- [ ] T034 [P] [US4] [A16] [U25] Red test: VIP promo is locked without a subscription, unlocked with one in `example/test/application/plus_gate_test.dart`
- [ ] T035 [P] [US4] [A17] [U23] Red test: a cancelled checkout restores the cart in `example/test/application/checkout_cancel_test.dart`

### Implementation for User Story 4

- [ ] T036 [US4] Generate the WAL checkout use case (`ZfaDurableUseCase`) via `zfa make`
- [ ] T037 [US4] Wire the webview 3DS + tracker adapters in `example/lib/src/infrastructure/webview/`
- [ ] T038 [US4] Wire purchase entitlements and the subscription policy middleware in `example/lib/src/application/checkout/`
- [ ] T039 [US4] Build the checkout UI with the journal state in `example/lib/src/presentation/checkout/`

**Checkpoint**: Money path proven exactly-once.

---

## Phase 7: User Story 5 - Navigator 2.0, guards, deep links (Priority: P1)

**Goal**: Generated routing with per-tab stacks, guards, cold-start links and share.

### Tests for User Story 5 (REQUIRED)

- [ ] T040 [P] [US5] [A18] [U26] [U27] [U31] Red test: each tab keeps its nested back stack in `example/test/routing/delegate_test.dart`
- [ ] T041 [P] [US5] [A19] [U28] [U29] Red test: `/checkout` redirects unauthenticated users and returns afterwards in `example/test/routing/guards_test.dart`
- [ ] T042 [P] [US5] [A20] [U30] Red test: `/admin/*` refuses non-admins with a typed verdict in `example/test/routing/guards_test.dart`
- [ ] T043 [P] [US5] [A21] [U32] [U33] Red test: a cold-start product link opens the PDP in `example/test/routing/deep_link_test.dart`
- [ ] T044 [P] [US5] [A22] [U35] Red test: share invokes the OS share sheet with the product URL in `example/test/routing/share_test.dart`
- [ ] T045 [P] [US5] [A23] [U34] Red test: a redirect loop terminates in the fallback in `example/test/routing/guards_test.dart`

### Implementation for User Story 5

- [ ] T046 [US5] Generate the route table, guards and tab shell via `zfa make route`
- [ ] T047 [US5] Wire the intents deep-link bridge and share service in `example/lib/src/application/routing/`
- [ ] T048 [US5] Replace the ad-hoc shell navigation with the generated delegate in `example/lib/main.dart`

**Checkpoint**: Routing proven end to end.

---

## Phase 8: User Story 6 - Localization and desktop UX (Priority: P2)

**Goal**: Six locales, direction, currency and desktop shortcuts.

### Tests for User Story 6 (REQUIRED)

- [ ] T049 [P] [US6] [A24] [U9] Red test: each of the six locales updates strings and direction without restart in `example/test/presentation/market_matrix_test.dart`
- [ ] T050 [P] [US6] [A25] [U12] Red test: `ar`/`he` render the whole surface RTL in `example/test/presentation/market_matrix_test.dart`
- [ ] T051 [P] [US6] [A26] [U11] Red test: an unsupported country falls back to the documented market in `example/test/presentation/market_matrix_test.dart`
- [ ] T052 [P] [US6] [A27] [U36] Red test: each shortcut dispatches the same intent as its on-screen action in `example/test/presentation/shortcuts_test.dart`

### Implementation for User Story 6

- [ ] T053 [US6] Wire the market matrix into `ZfaMarketScope` and `Directionality` in `example/lib/app.dart`
- [ ] T054 [US6] Add `ZfaPlatformMenuBar` and `ZfaIntentShortcuts` in `example/lib/app.dart`

**Checkpoint**: All six stories independently functional.

---

## Phase 9: Polish & Cross-Cutting Concerns

- [ ] T055 Boundary fuzz proof across every generated wire codec in `test/domain/wire_boundary_fuzz_test.dart`
- [ ] T056 Run `zfa tdd verify` and record the red-green evidence in `specs/003-storefront-routing/tdd/cycle-log.md`
- [ ] T057 Reach 100% line coverage and 100% mutation kill rate on hand-written surfaces
- [ ] T058 `dart format --set-exit-if-changed` + `dart analyze --fatal-infos` clean across `lib test example`
- [ ] T059 Run the quickstart matrix end-to-end
- [ ] T060 Open the stacked PR once ZC-002 merges and hand it to the pool

---

## Dependencies & Execution Order

- Setup → Foundational → US1 → US2 → US3 → US4 → US5 → US6 → Polish.
- US4 (checkout) consumes the cart from 002; US5 (routing) is independent of US3/US4 tests but hosts their screens.
- Within a story: red test → generated model/use case → controller → widget.

### Parallel Opportunities

- Test tasks are parallel within each story (T011-T015, T019-T022, T025-T028, T031-T035, T040-T045, T049-T052).

---

## Implementation Strategy

### MVP First

1. Setup + Foundational.
2. US1 (SDUI) → validate independently.
3. US2 → US3 → US4 → US5 → US6, each validated before the next.

---

## Notes

- Never hand-edit `*.zorphy.dart` or generated `.zfa.dart` output.
- Every UI behavior is asserted by `UiNode` tree/diff on a deterministic `contractId`.
- Commit after each green cycle; keep the TDD cycle log current.
- [ ] T061 [U17] Red test: an outbox write for a deleted entity settles as a typed skip in `example/test/application/sync_deleted_test.dart`
