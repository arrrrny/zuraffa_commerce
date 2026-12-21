# Feature Specification: ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard

**Feature Branch**: `004-identity-merchant-dashboard`

**Created**: 2026-12-18

**Status**: Draft

**Input**: User description: "ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard for zuraffa_commerce (IMPLEMENTATION_PLAN.md Phase 4, GitHub issue #4)"

## User Scenarios & Testing *(mandatory)*

> **The `AC-<n>` lines are criterion declarations, not status**: the TDD auditor counts only `- [ ]` items, so never check one off - a checked criterion silently drops out of `criteria_total` and revives the vacuous 0/0 audit.

### User Story 1 - Sign in and keep the guest cart (Priority: P1)

A shopper fills a cart anonymously, then signs in (or creates an account). Their guest cart is merged into the authenticated customer cart exactly once - no items lost, no items duplicated - and the merged cart survives an app restart.

**Why this priority**: Checkout is worthless if sign-in drops the cart; identity is the gate for every later merchant/customer flow.

**Independent Test**: Drive a fake auth/session stack: add two guest lines, sign in, assert the cart contains the union with quantities per the merge policy; sign in again and assert nothing changed (idempotent).

**Acceptance Scenarios**:

- [ ] AC-1: **Given** a guest cart with lines A and B, **When** the shopper signs in as a customer with an empty cart, **Then** the customer cart has A and B and the guest cart is empty. _(traces SC-001, FR-001)_
- [ ] AC-2: **Given** a guest cart with line A (qty 2) and a customer cart already holding A (qty 1), **When** the shopper signs in, **Then** A has qty 3 in a single line and a merge record exists for that guest session. _(traces SC-001, FR-002)_
- [ ] AC-3: **Given** a guest cart already merged for a session, **When** sign-in completes again (retry/duplicate event), **Then** the cart is unchanged and no second merge record is written. _(traces SC-001, FR-001)_
- [ ] AC-4: **Given** a signed-in shopper with a cart, **When** the app restarts, **Then** the cart and session are restored from local persistence. _(traces FR-003)_

---

### User Story 2 - Switch between shopper and merchant profiles (Priority: P1)

The same device holds a shopper profile and a store-admin profile. Switching profiles swaps the entire visible state (cart, wishlist, dashboard) with no leakage: shopper data never appears in the admin profile or vice versa.

**Why this priority**: The example app demos both personas; isolation is a security-relevant requirement, and `ZfaStore` namespace isolation is a core fleet capability.

**Independent Test**: Write entities under both profiles in the same process; switch back and forth; assert each profile only reads its own records and that a switch emits the active-profile change event.

**Acceptance Scenarios**:

- [ ] AC-5: **Given** a shopper profile and an admin profile on one device, **When** the active profile is the shopper, **Then** cart/wishlist queries return only shopper records and dashboard queries are denied or empty. _(traces SC-003, FR-004)_
- [ ] AC-6: **Given** the admin profile is active, **When** the user switches to shopper, **Then** exactly one active-profile change event is emitted and the shopper's prior session state is restored. _(traces SC-003, FR-005)_
- [ ] AC-7: **Given** an admin-only operation, **When** it runs under the shopper profile, **Then** it fails with a typed authorization failure rather than silently reading admin data. _(traces FR-005, FR-015)_

---

### User Story 3 - Local persistence and merchant media storage (Priority: P2)

All commerce entities, the checkout WAL and the sync outbox survive restarts on local storage. A merchant uploads product gallery images and return-claim photos to a bucket, and a shopper can download a PDF order invoice.

**Why this priority**: Durability underpins offline-first behavior; media flows unblock the merchant dashboard and return claims.

**Independent Test**: Write entities/WAL/outbox entries, restart the store, assert full replay; upload and download assets through the mock-first bucket port and assert content round-trips.

**Acceptance Scenarios**:

- [ ] AC-8: **Given** a pending checkout WAL entry and three outbox entries, **When** the process restarts, **Then** all four are replayed and the WAL finishes exactly once (idempotent). _(traces SC-002, FR-006)_
- [ ] AC-9: **Given** a merchant gallery image, **When** it is uploaded, **Then** the bucket holds it under the merchant's namespace and the returned asset reference can be read back byte-identical. _(traces FR-007)_
- [ ] AC-10: **Given** an order with an invoice, **When** the shopper requests the invoice, **Then** a PDF asset is fetched and handed to the presentation layer. _(traces FR-007)_
- [ ] AC-11: **Given** the bucket endpoint is unreachable, **When** an upload is attempted, **Then** the failure is a typed storage failure and the outbox keeps the operation for retry. _(traces FR-007, FR-015)_

---

### User Story 4 - Permissions, notifications, messaging and file picks (Priority: P2)

Camera/photos/notification permission requests surface typed outcomes. The notification center lists order-shipment and back-in-stock alerts, and tapping one routes to the right place. Buyer-support chat exchanges messages with reactions. A merchant uploads a CSV catalog and attaches a return photo picked from disk.

**Why this priority**: These are the platform seams (OS permissions, pushes, files) that the example must demo to be credible; each is independently demoable.

**Independent Test**: Fake permission dialogs in granted/denied states and assert typed results; enqueue notifications and tap them; post/receive chat messages; pick a CSV and a photo fixture.

**Acceptance Scenarios**:

- [ ] AC-12: **Given** the OS denies camera access, **When** a QR scan is requested, **Then** the result is a typed permission-denied failure with the denied capability named, and no crash or silent no-op. _(traces SC-004, FR-008)_
- [ ] AC-13: **Given** a shipment notification, **When** it is tapped, **Then** the router lands on the order detail for that order; a back-in-stock tap lands on the product page. _(traces FR-009)_
- [ ] AC-14: **Given** an open support thread, **When** the buyer sends a message, **Then** it appears in the thread, is echoed to the support side, and a reaction can be attached to it. _(traces FR-010)_
- [ ] AC-15: **Given** a merchant CSV file, **When** it is picked and imported, **Then** new products appear in the catalog and malformed rows are reported per row without aborting the valid rows. _(traces FR-011)_
- [ ] AC-16: **Given** a return claim in progress, **When** the shopper attaches a photo, **Then** the photo is stored and linked to the claim. _(traces FR-012)_

---

### User Story 5 - Merchant operations dashboard and diagnostics (Priority: P3)

A dashboard tab shows live feature-flag toggles, an app-version gate, circuit-breaker/connectivity status, and WAL/outbox health counters. Checkout and catalog operations emit telemetry spans, and one tap exports a PII-redacted flight-recorder diagnostic bundle.

**Why this priority**: It is the operations lens over everything built in stories 1-4; valuable but last in the dependency order.

**Independent Test**: Render the dashboard against a fake services tree; flip a flag and assert the dependent feature changes; force a breaker open and assert the banner; export diagnostics and assert PII is redacted while order IDs/SKUs survive.

**Acceptance Scenarios**:

- [ ] AC-17: **Given** the dashboard tab, **When** a feature flag is toggled, **Then** the flag service reports the new value and the affected UI reacts within the same session. _(traces SC-005, FR-013)_
- [ ] AC-18: **Given** the connectivity service reports offline, **When** the dashboard renders, **Then** the status banner shows offline and the breaker state. _(traces SC-005, FR-013)_
- [ ] AC-19: **Given** a pending WAL and a non-empty outbox, **When** the dashboard renders, **Then** the counters match the underlying stores. _(traces SC-005, FR-013)_
- [ ] AC-20: **Given** a checkout with a customer email in context, **When** a diagnostic export is produced, **Then** the email is redacted but order IDs and SKUs are preserved. _(traces SC-006, FR-014)_
- [ ] AC-21: **Given** a catalog fetch and a checkout, **When** they complete, **Then** each produced at least one telemetry span with a status. _(traces FR-014)_

### Edge Cases

- Sign-in merge racing with an in-flight guest add-to-cart: the merge must serialize against cart mutations (no lost line).
- Merge of a guest cart whose variant no longer exists in the catalog: drop that line, record why, keep the rest.
- Profile switch while a checkout WAL entry is mid-flight: the entry stays bound to the profile that created it.
- Two rapid notification taps for the same order: routing is idempotent (one navigation, not two).
- CSV with a duplicated SKU: last row wins and the conflict is reported.
- Diagnostic export while a span is open: the export captures a consistent snapshot.
- Storage quota exceeded on upload: typed failure, no partial asset reference left behind.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST merge an anonymous guest cart into the authenticated customer cart exactly once per guest session, with a durable merge journal making retries idempotent.
- **FR-002**: The system MUST define and apply a documented line-merge policy for the same variant (quantities sum into one line) and MUST drop variants missing from the catalog while reporting them.
- **FR-003**: The system MUST persist the customer session and restore it on restart, including the active profile and its cart.
- **FR-004**: The system MUST host at least two isolated profiles per device (shopper, store admin) whose data namespaces never leak across each other.
- **FR-005**: The system MUST emit an active-profile change event exactly once per switch and MUST authorize admin-only operations against the active profile, returning typed authorization failures otherwise.
- **FR-006**: The system MUST persist all commerce entities, checkout WAL entries and sync-outbox entries in local durable storage and replay them on startup, finishing each WAL entry at most once.
- **FR-007**: The system MUST provide a mock-first object-storage port for uploading merchant gallery assets and return-claim photos and downloading order invoice PDFs, returning typed storage failures on transport errors.
- **FR-008**: The system MUST convert OS permission outcomes (camera, photos, notifications) into typed success/denied/blocked results naming the capability, with no untyped catch at the boundary.
- **FR-009**: The system MUST provide a notification center with shipment and back-in-stock notifications whose taps route to order detail and product pages respectively, idempotently.
- **FR-010**: The system MUST provide buyer-support messaging with message delivery through the reaction bus and reaction attachment.
- **FR-011**: The system MUST support picking and importing a merchant CSV catalog where malformed rows are reported individually and valid rows are imported.
- **FR-012**: The system MUST support attaching a picked photo to a return claim and storing it via the object-storage port.
- **FR-013**: The system MUST expose a merchant dashboard summarizing feature flags (toggleable), app-version gate, circuit-breaker/connectivity status, and WAL/outbox health counters from live services.
- **FR-014**: The system MUST emit telemetry spans for catalog fetches and checkout operations and MUST export a one-tap diagnostic bundle that redacts PII (emails, names) while preserving order IDs and SKUs.
- **FR-015**: All boundary failures in this feature MUST be typed `AppFailure` variants (permission, authorization, storage, transport, validation), never bare exceptions.

### Key Entities

- **CustomerSession**: the signed-in customer identity, active profile and restore token.
- **ProfileTenant**: one isolated profile (shopper or admin) bound to a store namespace.
- **CartMergeRecord**: journal entry proving a guest cart was merged into a customer cart (guest id, customer id, outcome, dropped lines).
- **MediaAsset**: an uploaded or downloaded object (bucket, key, content type, checksum, owner).
- **NotificationItem**: a queued push (kind: shipment/back-in-stock, target reference, read state).
- **SupportMessage**: a chat message in a thread with optional reactions.
- **DashboardSnapshot**: the counters and service states rendered by the dashboard.
- **DiagnosticExport**: the redacted flight-recorder bundle with its span references.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Signing in with a non-empty guest cart never loses or duplicates a cart line across 100% of merge scenarios in the test matrix (empty target, overlapping variant, missing variant, repeated sign-in).
- **SC-002**: After a simulated crash mid-checkout, 100% of committed WAL entries complete exactly once on restart, and 0 completed entries are re-executed.
- **SC-003**: A profile switch leaves 0 cross-profile records visible in either direction, asserted by reading every store collection under both profiles.
- **SC-004**: Every permission outcome path (granted, denied, blocked) yields a typed result - 0 untyped failures at the boundary, as asserted by the boundary fuzz harness.
- **SC-005**: Dashboard counters match the underlying WAL/outbox stores in 100% of sampled states, including empty and backlogged ones.
- **SC-006**: A diagnostic export contains 0 occurrences of known PII fixtures (email, customer name) and 100% of order IDs and SKUs from the same fixture.
- **SC-007**: All feature behaviors are covered by red-green-refactor evidence and the feature's audit verdict is PASS or PASS_WITH_GAPS with no blocking finding.

## Assumptions

- Mock-first: the bucket, auth provider, permission dialogs, notifications and messaging are exercised through fake adapters with production-shaped ports; live backends stay behind the same ports.
- ZC-003 (storefront routing) is merged; this feature extends the example app's five-tab shell with an account/sign-in surface, a notifications surface, a support chat, and dashboard capabilities.
- Local durable storage is the fleet storage package over SQLite; object storage is the fleet MinIO package in mock mode.
- The webview-based 3DS/carrier flows from Phase 3 remain out of scope here; `arrrrny/zuraffa_webview#58` is an upstream dependency noted by the implementation plan, not a blocker for the identity/storage/messaging slices specified above.
- The example app remains a clean-room Shopify-like demo: six currencies, 176-country market context, deterministic mock scenarios.
- The repo constitution applies: domain types and use cases are generated with zorphy/zfa; no go_router/get_it/provider/hive_ce/json_serializable; English-only output.
