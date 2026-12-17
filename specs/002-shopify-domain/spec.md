# Feature Specification: ZC-002 Shopify-Like Domain + 100% Generated Use Cases + Mock Vendure

**Feature Branch**: `002-shopify-domain`

**Created**: 2026-12-17

**Status**: Draft

**Input**: User description: "[ZC-002] Shopify-like domain + 100% generated use cases + mock Vendure. Generate every domain archetype with zorphy create/build into colocated *.zorphy.dart parts: catalog (Collection with collectionId, StoreProduct with composite (sellerId, sku) plus handle, ProductVariant with (sellerId, sku, variantId), InventoryItem with (warehouseId, sku), ProductReview with (productKey, reviewId), StorefrontPage with slug), cart and checkout (Cart cartId, CartLine (cartId, variantKey), PromotionRule promoCode, CheckoutSession checkoutId, Order orderId, ReturnClaim (orderId, claimId)), customer and ops (CustomerProfile (tenantId, customerId), SupportMessage (threadId, messageId)). Generate @ZorphyIntent replaySafe command intents: BrowseCollectionIntent, SearchCatalogIntent, AddToCartIntent, ApplyPromoIntent, BeginCheckoutIntent, CompleteOrderIntent, ToggleWishlistIntent, SubmitReturnClaimIntent, SwitchMarketIntent, SwitchProfileIntent. Generate repositories over ZfaStoreAdapter<T> with indexed queries (by category, brand, slug, isWishlisted) and every v8 use-case shape via zfa make. Wire the fake GraphQL port with realistic multi-brand Shopify-style data across USD, EUR, GBP, TRY, JPY and AED, driven deterministically across all five scenario states. Quality gate: zfa tdd verify logs, 100% line coverage, 100% mutation kill rate, ZfaBoundaryFuzzRunner proof."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Shopper browses and searches the catalog (Priority: P1)

A shopper opens the storefront, browses a collection, searches for products, and opens a product detail view. Catalog reads are served from the local store first and fall back to the commerce transport only when the store has no answer.

**Why this priority**: Catalog read paths are the entry point for every other shopper flow (cart, checkout, wishlist). They also exercise the first generated repository and use case shapes.

**Independent Test**: Seed the fake commerce transport with the multi-brand catalog and assert collection listing, search, and product lookup through the generated use cases, in every scenario state.

**Acceptance Scenarios**:

1. **Given** a seeded catalog, **When** a shopper browses a collection, **Then** exactly that collection's products are returned with money formatted in the current market's currency.
2. **Given** a seeded catalog, **When** a shopper searches by a term matching one product, **Then** only that product is returned; a term matching nothing returns an empty result (never an error).
3. **Given** the `failure` scenario state, **When** the shopper browses, **Then** the surface receives a typed `AppFailure`, never an uncaught exception.
4. **Given** the `timeout` scenario state, **When** the shopper searches, **Then** the call resolves to a timeout failure within the configured budget.
5. **Given** a product with variants and stock, **When** its detail is opened, **Then** every variant and its stock badge is present, and out-of-stock variants are still listed but not addable.

---

### User Story 2 - Shopper manages a cart and applies promotions (Priority: P1)

A shopper adds variants to the cart, changes quantities, removes lines and applies promo codes. Cart writes are journaled so an interrupted session never loses or double-applies a line.

**Why this priority**: The cart is the state machine every monetization path depends on, and it is the first place where intents, durable writes and idempotency meet.

**Independent Test**: Drive add/update/remove/apply-promo intents against the seeded transport and assert the resulting cart document, including totals in the market currency and idempotent replay of each intent.

**Acceptance Scenarios**:

1. **Given** an empty cart, **When** a variant is added, **Then** one line exists with quantity 1 and the cart total equals that variant's price.
2. **Given** a cart with one line, **When** the same variant is added again, **Then** the line's quantity becomes 2 (no duplicate line).
3. **Given** a cart line, **When** its quantity is set to 0, **Then** the line is removed.
4. **Given** a valid promo code, **When** it is applied, **Then** the discount is reflected exactly once in the total; re-applying the same code changes nothing (idempotent).
5. **Given** an invalid promo code, **When** it is applied, **Then** the cart is unchanged and a typed failure naming the code is returned.
6. **Given** a cart mutation was journaled but the process died before completion, **When** the app restarts, **Then** recovery either completes the mutation exactly once or leaves the cart unchanged.

---

### User Story 3 - Shopper completes checkout durably (Priority: P1)

A shopper begins checkout, confirms shipping and payment, places the order, and can later submit a return claim. Checkout is a multi-step durable flow: each step is resumable and never double-charges.

**Why this priority**: Checkout is the money path; its durability and idempotency requirements are the strongest in the feature.

**Independent Test**: Run the durable checkout use case against the fake transport with injected faults between steps and assert exactly one order is created for repeated or resumed runs.

**Acceptance Scenarios**:

1. **Given** a cart, **When** checkout begins, **Then** a checkout session snapshot is created and the cart is locked for the duration.
2. **Given** a checkout session, **When** the order is completed twice with the same idempotency key, **Then** exactly one order exists.
3. **Given** a crash injected after payment but before order persistence, **When** the task runner resumes, **Then** the order is completed exactly once (no double charge, no lost order).
4. **Given** a completed order, **When** a return claim is submitted, **Then** the claim is attached to that order and visible in history.
5. **Given** the `cancelled` scenario state mid-checkout, **Then** the checkout aborts with a cancelled failure and the cart is restored unlockable.

---

### User Story 4 - Shopper and admin switch markets and profiles (Priority: P2)

The same storefront runs under six currencies and multiple customer profiles. Switching market re-renders prices and direction without losing cart contents; switching profile swaps tenant-scoped data.

**Why this priority**: Multi-market and multi-tenant behavior cuts across every entity and must be designed in from the start.

**Independent Test**: Switch across all six market samples and two profiles, asserting cart survival, price re-formatting, RTL direction for `ar`/`he`, and tenant isolation.

**Acceptance Scenarios**:

1. **Given** a cart, **When** the market switches from USD to TRY, **Then** the cart lines and quantities survive and prices render in TRY.
2. **Given** the market `ar-AE` or `he-IL`, **When** the storefront renders, **Then** the direction is RTL and amounts use the market's currency.
3. **Given** two customer profiles, **When** the profile switches, **Then** orders and cart of the other profile are not visible.
4. **Given** a wishlist item, **When** it is toggled offline, **Then** it persists locally and syncs through the outbox when connectivity returns.

---

### User Story 5 - Support conversation and ops views (Priority: P2)

A buyer chats with store support about an order; the merchant sees live stock, orders and support threads.

**Why this priority**: Messaging exercises the stream use-case shape, and the ops views exercise the remaining repositories.

**Independent Test**: Send a support message and assert it appears in the stream-backed thread; assert the admin views read the same store.

**Acceptance Scenarios**:

1. **Given** an order, **When** a buyer sends a support message, **Then** it appears in the thread stream with sender and timestamp.
2. **Given** a merchant dashboard, **When** stock changes through a mutation, **Then** the inventory view reflects it without a manual refresh.

---

### Edge Cases

- Composite-identity collisions: two products with the same SKU but different sellers must both exist; the same (sellerId, sku) must be one record.
- Money boundaries: zero amounts, negative refunds, and currencies with zero decimal digits (JPY) must format and total correctly.
- Market switch during an in-flight request: the response must not be applied under the wrong market.
- Cart line referencing a deleted variant: the line must degrade to an "unavailable" state, never crash the cart.
- Empty catalog / empty collections: rendered as empty results, not failures.
- Scenario state flips mid-stream: the stream must terminate with the typed failure, not hang.
- Idempotent replay after a WAL recovery: exactly-once effects for every intent marked replay-safe.
- Tenant leakage: a query without a tenant scope must fail closed, never return another tenant's rows.

## Requirements *(mandatory)*

### Functional Requirements

**Domain archetypes (all Zorphy-generated, zero hand-written)**

- **FR-001**: The catalog MUST provide `Collection` (identity `collectionId`), `StoreProduct` (composite identity `(sellerId, sku)` plus `handle`), `ProductVariant` (`(sellerId, sku, variantId)`), `InventoryItem` (`(warehouseId, sku)`), `ProductReview` (`(productKey, reviewId)`), and `StorefrontPage` (identity `slug`).
- **FR-002**: Cart and checkout MUST provide `Cart` (`cartId`), `CartLine` (`(cartId, variantKey)`), `PromotionRule` (`promoCode`), `CheckoutSession` (`checkoutId`), `Order` (`orderId`), and `ReturnClaim` (`(orderId, claimId)`).
- **FR-003**: Customer and ops MUST provide `CustomerProfile` (`(tenantId, customerId)`) and `SupportMessage` (`(threadId, messageId)`).
- **FR-004**: Every archetype MUST be generated by `zorphy create`/`add-field`/`build` into colocated `*.zorphy.dart` parts; no entity source class or `$Entity` declaration may be hand-written.
- **FR-005**: Every money-bearing field MUST use `ZfaMoney`, never a floating-point amount.
- **FR-006**: Every entity MUST carry the tenant/market fields its queries need (no implicit global state).

**Command intents**

- **FR-007**: The system MUST provide `@ZorphyIntent` commands marked replay-safe: `BrowseCollectionIntent`, `SearchCatalogIntent`, `AddToCartIntent`, `ApplyPromoIntent`, `BeginCheckoutIntent`, `CompleteOrderIntent`, `ToggleWishlistIntent`, `SubmitReturnClaimIntent`, `SwitchMarketIntent`, `SwitchProfileIntent`.
- **FR-008**: Replaying any replay-safe intent with the same identity MUST be a no-op on already-applied state (exactly-once effects).

**Repositories and use cases**

- **FR-009**: Repositories MUST be generated over `ZfaStoreAdapter<T>` with indexed queries by category, brand, slug and wishlist flag.
- **FR-010**: The use-case set MUST cover all four v8 shapes: `ZfaSyncUseCase` (tax/bundle/filtering), `ZfaUseCase` (catalog/cart/auth actions), `ZfaStreamUseCase` (live price/stock, messaging), `ZfaDurableUseCase` (`ZfaTaskRunner` + `ZfaMemo` for checkout and fulfillment).
- **FR-011**: Every repository, use case and controller MUST be generated by `zfa make`; `zfa doctor` must report clean.

**Mock commerce transport**

- **FR-012**: The fake GraphQL port MUST serve realistic multi-brand Shopify-style data (at least two sellers, at least six currencies: USD, EUR, GBP, TRY, JPY, AED).
- **FR-013**: The transport MUST be driven deterministically through all five scenario states (`happyPath`, `empty`, `failure`, `timeout`, `cancelled`).
- **FR-014**: The transport MUST be swappable to a live Vendure endpoint with no domain/use-case change.

**Quality**

- **FR-015**: Every behavior MUST carry red-green-refactor evidence verified by `zfa tdd verify`.
- **FR-016**: Executable line coverage MUST be 100% and the mutation kill rate 100% on hand-written surfaces.
- **FR-017**: Wire boundaries MUST be proven with `ZfaBoundaryFuzzRunner` (malformed payloads yield typed failures, never crashes).
- **FR-018**: The example app MUST surface the catalog, cart, checkout, market switch, support and ops flows built on these generated pieces.

### Key Entities

- **StoreProduct / ProductVariant**: catalog records with composite identity and stock references.
- **Cart / CartLine**: shopper's mutable basket, keyed by cart and variant.
- **PromotionRule / CheckoutSession / Order / ReturnClaim**: monetization documents and their durable lifecycle.
- **Collection / StorefrontPage / ProductReview / InventoryItem**: merchandising and stock records.
- **CustomerProfile / SupportMessage**: tenant-scoped identity and conversation records.
- **Scenario state**: the five-state policy that drives every mock transport answer.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Every catalog archetype round-trips through its generated wire codec unchanged, proven by a boundary fuzz run with zero crashes.
- **SC-002**: Replaying any replay-safe intent twice produces byte-identical store state after the first application.
- **SC-003**: Checkout fault injection between every pair of durable steps yields exactly one order and one charge.
- **SC-004**: All six market samples render prices and direction correctly, and a market switch preserves cart contents.
- **SC-005**: A tenant-scoped query can never observe another tenant's rows (proven by a negative test).
- **SC-006**: The five scenario states each produce their documented outcome on every transport-backed use case.
- **SC-007**: 100% executable line coverage and 100% mutation kill rate on hand-written surfaces, verified by the gates.
- **SC-008**: Zero hand-written domain/application classes: `zfa doctor` clean.

## Assumptions

- The upstream fleet packages (`zuraffa_core`, `zuraffa_graphql`, `zuraffa_vendure`, ...) expose the APIs this feature plans against; where a package is mid-release (e.g. `zuraffa_vendure#35`), the affected behavior is recorded blocked and not worked around.
- The fake GraphQL port is the default transport; a live endpoint remains opt-in configuration.
- The example app is the integration surface; the umbrella package re-exports everything the example needs.
- Scenario-state driving uses the commerce five-state policy (`CommerceScenarioState`), since the fleet's `MockScenarioPolicy` is agent-scoped.
- Money is always minor-unit integer + ISO currency; formatting is locale-aware per market.
