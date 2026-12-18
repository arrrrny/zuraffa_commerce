# Data Model: ZC-004

Archetypes are Zorphy-generated under `example/lib/src/domain/<entity>/` (identity annotations in brackets). Parts are `*.zorphy.dart`; nothing below is hand-written Dart.

## Entities

### CustomerSession [customerSessionId]
- `customerSessionId: String`
- `customerId: String?` (null = anonymous guest)
- `activeTenantId: String` (the active profile tenant)
- `restoreToken: String` (opaque token persisted for restart)
- `signedInAt: DateTime?`
- Invariants: one active session per device; `customerId == null` implies `activeTenantId == 'shopper'`.

### ProfileTenant [tenantId]
- `tenantId: String` (`shopper` | `admin`)
- `displayName: String`
- `storeNamespace: String` (isolated `ZfaStore` namespace)
- `role: String` (vocabulary: shopper, storeAdmin, support)
- Invariants: namespaces are unique per tenant; no record is readable under two tenants.

### CartMergeRecord [guestSessionId]
- `guestSessionId: String`
- `customerId: String`
- `mergedAt: DateTime`
- `mergedLineCount: int`
- `droppedVariantKeys: List<String>`
- `outcome: String` (vocabulary: merged, noGuestCart, alreadyMerged)
- Invariants: at most one record per guest session (idempotency key for the merge).

### MediaAsset [bucket, objectKey]
- `bucket: String`
- `objectKey: String`
- `contentType: String`
- `checksum: String`
- `ownerTenantId: String`
- `kind: String` (vocabulary: galleryImage, returnClaimPhoto, invoicePdf)
- Invariants: checksum matches the stored bytes; objects never cross tenants.

### NotificationItem [notificationId]
- `notificationId: String`
- `kind: String` (vocabulary: shipment, backInStock)
- `targetRef: String` (orderId or product slug)
- `title: String`
- `createdAt: DateTime`
- `readAt: DateTime?` (null = unread)
- `consumedAt: DateTime?` (set when a tap navigated - blocks a second navigation)
- Invariants: a consumed notification cannot be consumed again.

### SupportMessage [threadId, messageId]
- `threadId: String`
- `messageId: String`
- `sender: String` (buyer | support)
- `body: String`
- `sentAt: DateTime`
- `reactions: List<String>`
- Invariants: message ids are unique per thread; reactions are idempotent per emoji.

### DashboardSnapshot [snapshotId]
- `snapshotId: String`
- `capturedAt: DateTime`
- `featureFlags: List<String>` (enabled flag names)
- `appVersionGate: String` (allowed | updateRequired | blocked)
- `circuitBreakerState: String`
- `connectivity: String` (online | offline)
- `walPending: int`
- `outboxPending: int`
- Invariants: counters equal the underlying stores at capture time.

### DiagnosticExport [exportId]
- `exportId: String`
- `createdAt: DateTime`
- `spanCount: int`
- `redactedFields: List<String>`
- `preservedFields: List<String>`
- `bundleJson: String`
- Invariants: known PII fixtures never appear in `bundleJson`; order IDs and SKUs do.

## Intents (replay-safe)

- `SignInIntent` (customerId)
- `SignOutIntent`
- `SwitchProfileIntent` (tenantId)
- `MergeGuestCartIntent` (guestSessionId)
- `UploadMediaIntent` (mediaKind, objectKey)
- `DownloadInvoiceIntent` (orderId)
- `RequestPermissionIntent` (capability)
- `QueueNotificationIntent` (kind, targetRef)
- `TapNotificationIntent` (notificationId)
- `SendSupportMessageIntent` (threadId, body)
- `ReactToMessageIntent` (threadId, messageId, emoji)
- `ImportCatalogCsvIntent` (filePath)
- `AttachReturnPhotoIntent` (claimId, filePath)
- `ToggleFeatureFlagIntent` (flag)
- `ExportDiagnosticsIntent`

## String vocabularies

The shipped entities carry these as `String` fields - no Dart enum exists in
this slice - and the values below are the documented vocabulary.

- `ProfileTenant.role`: shopper, storeAdmin, support
- `CartMergeRecord.outcome`: merged, noGuestCart, alreadyMerged
- `MediaAsset.kind`: galleryImage, returnClaimPhoto, invoicePdf
- `NotificationItem.kind`: shipment, backInStock
- `PermissionGateway.ensure` capability: camera, photos, notifications
- `PermissionGateway.ensure` outcome: granted, denied, blocked

## Relationships

```text
CustomerSession 1 ── * ProfileTenant          (active tenant pointer)
CustomerSession 1 ── * CartMergeRecord        (one per guest session merged)
ProfileTenant   1 ── * MediaAsset            (ownerTenantId)
ProfileTenant   1 ── * SupportMessage        (authorRole)
NotificationItem * ── 1 target (Order | StoreProduct) via targetRef
DashboardSnapshot * ── 1 services snapshot
DiagnosticExport  * ── 1 span window
```

## State transitions

- **Session**: anonymous → signedIn → (switch profile)* → signedOut. Sign-out clears the active tenant to `shopper` but keeps the persisted cart of the customer until the next sign-in.
- **Merge**: pending → merged | alreadyMerged | noGuestCart (terminal once the record is written).
- **Notification**: queued → shown → consumed (tap) ; queued → read (dismiss without navigation).
- **Upload**: pending → stored | failed (outbox retains on failure).
