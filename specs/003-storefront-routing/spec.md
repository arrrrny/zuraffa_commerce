# Feature Specification: ZC-003 Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL

**Feature Branch**: `003-storefront-routing`

**Created**: 2026-12-17

**Status**: Draft

**Input**: User description: "[ZC-003] Storefront UI + Nav 2.0 + 176-country RTL: SDUI storefront, rich PDP, offline wishlist/cart sync, WAL checkout with 3DS webview, gift cards and VIP subscription gating, zero-go_router Navigator 2.0 with guards and deep links, localization and desktop UX."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - SDUI storefront renders server-shaped screens (Priority: P1)

A shopper opens the storefront and sees a server-driven home screen - hero carousel, flash collections and promo grids - rendered from a `UiScreenDocument` through `ZfaSlotNode`s. Every interactive element carries a deterministic `contractId`, and large grids are virtualized.

**Why this priority**: The SDUI surface is how the storefront is shaped without redeploying the app; every later screen reuses it.

**Independent Test**: Feed a fixed `UiScreenDocument` JSON and assert the rendered `UiNode` tree by `contractId`, then edit one node and assert the diff is exactly that node.

**Acceptance Scenarios**:

1. **Given** a home `UiScreenDocument`, **When** it renders, **Then** the tree contains one node per declared slot, each with a stable `contractId`.
2. **Given** the same document twice, **When** rendered twice, **Then** the two trees are identical (deterministic).
3. **Given** a document with an unknown slot type, **When** rendered, **Then** that slot degrades to a documented fallback and the rest still renders.
4. **Given** a 500-item promo grid, **When** it renders, **Then** only the visible window is built (virtualized).

---

### User Story 2 - Rich product detail with markdown guides (Priority: P1)

A shopper opens a product and sees variant swatches, stock badges, a market-formatted price, and markdown-rendered size guides and specs. The screen expresses all five async states.

**Independent Test**: Render the PDP for each `AsyncSlice` state (`idle`, `loading`, `ready`, `error`, `refreshing`) and assert the visible surface for each, including the markdown blocks.

**Acceptance Scenarios**:

1. **Given** a product, **When** the PDP opens, **Then** every variant is a swatch with a stock badge and out-of-stock variants cannot be added.
2. **Given** a size-guide markdown page, **When** it renders, **Then** its blocks appear in the `UiNode` tree.
3. **Given** the loading state, **Then** a skeleton shows; **Given** error, **Then** a retry affordance with the typed failure; **Given** refreshing, **Then** the old content stays visible.
4. **Given** a price, **When** the market changes, **Then** the PDP re-renders it in the new currency without refetching.

---

### User Story 3 - Offline-first wishlist and saved filters (Priority: P2)

A shopper toggles wishlist items and saved filters offline; changes are queued and drained when connectivity returns, with local-wins conflict resolution.

**Independent Test**: Toggle offline, cut the transport, assert the outbox holds the writes, restore connectivity and assert exactly-once drain.

**Acceptance Scenarios**:

1. **Given** offline, **When** a wishlist item toggles, **Then** the local store updates immediately and the outbox records the write.
2. **Given** a queued write, **When** connectivity returns, **Then** it drains once and the outbox empties.
3. **Given** a remote conflict, **When** the drain merges, **Then** local wins and the merged value is stored.
4. **Given** a crash mid-drain, **When** the app restarts, **Then** no write is applied twice.

---

### User Story 4 - WAL checkout with 3DS, gift cards and VIP gating (Priority: P1)

A shopper checks out through a journaled, idempotent flow: the payment step opens a 3DS webview, gift cards are redeemed through purchase entitlements, and a "Zuraffa Plus" subscription gates free shipping and early access.

**Independent Test**: Run checkout with faults injected at every journal step and assert exactly one order and one charge; then assert VIP gating flips with the subscription.

**Acceptance Scenarios**:

1. **Given** a cart, **When** checkout runs, **Then** every step is journaled and resumable from the WAL.
2. **Given** a 3DS challenge, **When** the webview completes, **Then** the payment is confirmed exactly once.
3. **Given** a gift card code, **When** it is redeemed, **Then** the entitlement is claimed idempotently and the balance is credited once.
4. **Given** no Zuraffa Plus subscription, **When** a VIP promo is queried, **Then** it is locked; **Given** a subscription, **Then** it unlocks.
5. **Given** a cancelled checkout, **Then** the cart is restored and the journal is closed.

---

### User Story 5 - Navigator 2.0 routing, guards and deep links (Priority: P1)

The app routes through generated Navigator 2.0 (tab shell + router delegate + information parser) with guards on `/checkout` and `/admin/*`, cold-start deep links and native sharing.

**Independent Test**: Parse a deep link, drive the delegate, and assert the resulting route state, guard redirects and tab stack.

**Acceptance Scenarios**:

1. **Given** the tab shell, **When** each of the five tabs is selected, **Then** its nested navigator keeps its own back stack.
2. **Given** an unauthenticated user, **When** `/checkout` is requested, **Then** the guard redirects to the login route and returns afterwards.
3. **Given** a non-admin, **When** `/admin/orders` is requested, **Then** it is refused with a typed redirect.
4. **Given** a cold-start `zuraffacommerce://product/trail-shoe` link, **When** the app starts, **Then** the PDP for that slug is the initial route.
5. **Given** a product, **When** share is invoked, **Then** the OS share sheet receives the product URL.

---

### User Story 6 - 176-country localization and desktop UX (Priority: P2)

The shopper switches locale (en, tr, de, ar, he, ja), currency and text direction instantly; desktop users get a native menu bar and keyboard shortcuts.

**Independent Test**: Cycle all six locales and assert strings, currency formatting and direction; trigger each shortcut and assert its intent.

**Acceptance Scenarios**:

1. **Given** any supported locale, **When** it is selected, **Then** strings and direction update without a restart.
2. **Given** `ar` or `he`, **Then** the whole surface is RTL, including the tab bar.
3. **Given** an unsupported country, **When** the market resolves, **Then** a documented fallback market is used.
4. **Given** macOS, **When** the menu shortcut fires, **Then** the same intent as the on-screen action is dispatched.

---

### Edge Cases

- A deep link to an unknown slug resolves to a not-found route, never a crash.
- A guard redirect loop (checkout → login → checkout) must terminate with a documented fallback.
- An outbox write for a deleted entity drains as a typed skip, not a retry storm.
- 3DS webview dismissal mid-challenge leaves the checkout resumable.
- Market switch during a stream: stale events are ignored.
- RTL layout of money strings: the currency stays attached to the amount.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The storefront MUST render `UiScreenDocument`s through `ZfaSlotNode`s with deterministic `contractId`s and virtualized collections.
- **FR-002**: The PDP MUST express all five `AsyncSlice` states and render markdown guides through the markdown package.
- **FR-003**: Wishlist and saved filters MUST be offline-first: local write, outbox record, exactly-once drain, local-wins three-way merge.
- **FR-004**: Checkout MUST be journaled in the WAL with an idempotency store (`replayPolicy: safe`) and supervised recovery.
- **FR-005**: 3DS payment confirmation and the carrier tracker MUST run through the webview port.
- **FR-006**: Gift cards MUST redeem through purchase entitlements exactly once.
- **FR-007**: Zuraffa Plus gating MUST be enforced by a policy middleware over subscription state.
- **FR-008**: Routing MUST be generated Navigator 2.0 (delegate, information parser, tab shell) with guards on `/checkout` and `/admin/*`.
- **FR-009**: Cold-start deep links and native sharing MUST flow through the intents package.
- **FR-010**: The market switcher MUST update locale, currency and direction instantly for the 176-country matrix with documented fallbacks.
- **FR-011**: Desktop MUST expose the platform menu bar and intent shortcuts.
- **FR-012**: Every behavior MUST be driven by the TDD loop with 100% coverage and mutation kill on hand-written surfaces.

### Key Entities

- **UiScreenDocument / UiNode**: the SDUI tree and its stable node identities.
- **AsyncSlice**: the five-state async value.
- **ZfaSyncOutbox entry**: a queued offline write with its merge policy.
- **Checkout journal record**: a WAL step with its idempotency key.
- **Route state**: the parsed location, matched route and tab stack.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Rendering the same SDUI document twice yields identical trees, and editing one node changes exactly one node.
- **SC-002**: Every PDP async state has a distinct, asserted surface.
- **SC-003**: An offline toggle drains exactly once on reconnect, proven by a crash mid-drain.
- **SC-004**: Checkout fault injection at every step boundary yields exactly one order and one charge.
- **SC-005**: All guard redirects terminate; every deep link resolves to a route.
- **SC-006**: Six locales render with correct strings, currency and direction, including full RTL.
- **SC-007**: 100% line coverage and mutation kill on hand-written surfaces.

## Assumptions

- The 001/002 foundation (umbrella, bundle, domain) is available; this feature builds on it.
- Platform-dependent surfaces (webview, purchase, subscriptions, permissions) use the mock-first adapters in headless hosts.
- `zuraffa_vendure`'s live transport remains blocked upstream; the fake transport serves the flows.
- The 176-country matrix is data-driven (a market table), with the six demo locales selectable.
