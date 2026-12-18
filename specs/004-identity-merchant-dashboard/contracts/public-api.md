# Contracts: ZC-004

## Umbrella package contract

The `zuraffa_commerce` public surface must not change for this feature: the barrels (`zuraffa_commerce.dart`, `commerce.dart`, `ui.dart`, `plugins.dart`, `ai.dart`, `native.dart`, `testing.dart`) already export the ten fleet packages in scope. `api.txt` therefore stays byte-identical unless a shared port is added here - the plan avoids that.

## App-level ports (example app, composed by constructor injection)

Every method returns `Future<Result<T, AppFailure>>` or a typed value; no port throws.

```text
ShopperSessionService
  signIn({required String customerId, required String restoreToken,
          String tenantId = 'shopper', DateTime? at})
    -> Future<Result<CustomerSession, AppFailure>>
  signOut() -> Future<Result<void, AppFailure>>   // deletes the persisted session
  restore() -> Future<Result<CustomerSession?, AppFailure>>
  current -> CustomerSession?

ProfileSwitchService
  switchTo(String tenantId) -> Result<ProfileTenant, AppFailure>  // unknown tenant = typed Err
  active -> ProfileTenant?                    // null when the active tenant has no profile
  changes -> Stream<ProfileTenant>
  dispose() -> void

CartMergeService
  merge({required String guestSessionId, required String customerId,
         required DateTime now, required List<CartLine> guestLines,
         required List<CartLine> customerLines,
         required bool Function(String variantKey) variantExists})
    -> Future<Result<({List<CartLine> merged, CartMergeRecord record}), AppFailure>>
  serialized<T>(Future<T> Function() action) -> Future<T>

MediaBucketPort
  upload(MediaAsset asset, List<int> bytes) -> Future<Result<MediaAsset, AppFailure>>
  download(MediaAsset asset) -> Future<Result<List<int>, AppFailure>>
  list(String bucket, {required String ownerTenantId, String? prefix})
    -> Future<Result<List<String>, AppFailure>>

PermissionGateway
  ensure(String capability) -> Future<Result<String, AppFailure>>
  authorizeAdmin() -> Result<void, AppFailure>   // RBAC via the active profile

NotificationCenter
  queue({required String kind, required String targetRef, required String title,
         DateTime? at}) -> Future<Result<NotificationItem, AppFailure>>
  tap(String notificationId) -> Future<Result<NotificationItem, AppFailure>>
  dismiss(String notificationId) -> Future<Result<NotificationItem, AppFailure>>
  static locationFor(String kind, String targetRef) -> String

SupportChat
  send(String threadId, String body, {String authorRole = 'buyer'})
    -> Future<Result<SupportMessage, AppFailure>>
  react(String threadId, String messageId, String emoji)
    -> Future<Result<SupportMessage, AppFailure>>
  messagesFor(String threadId) -> Stream<SupportMessage>

FilePickPort
  pick() -> Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>

CatalogCsvImporter
  import(String csv)
    -> Future<Result<({int imported, List<({int row, String reason})> errors,
                       List<String> conflicts}), AppFailure>>

Telemetry
  span(String name) -> SpanHandle
  exportDiagnostics() -> DiagnosticExport     // redacted; never a Result
  spans -> List<SpanRecord>

DashboardService
  snapshot() -> DashboardSnapshot
  toggleFlag(String flag) -> Future<Result<bool, AppFailure>>

InvoiceService
  invoiceFor(String orderId, {String tenantId = 'shopper'})
    -> Future<Result<List<int>, AppFailure>>

ReturnPhotoService
  attach({required String orderId, required String claimId})
    -> Future<Result<({MediaAsset? photo}), AppFailure>>

MediaOutbox
  enqueue(String operation, Map<String, Object?> payload) -> Future<ZfaWalRecord>
  drain(Future<void> Function(ZfaWalRecord record) send)
    -> Future<({int sent, AppFailure? lastFailure})>

CheckoutJournal
  enqueue(String intentName, Map<String, Object?> payload) -> Future<ZfaWalRecord>
  replay(Future<void> Function(ZfaWalRecord record) run) -> Future<int>
```

## Typed failure map

| Failure | AppFailure variant | Source |
|---|---|---|
| OS permission denied/blocked | `policyDenied` code `permission_denied` (`permissionDenied(capability)`) | PermissionGateway.ensure |
| Non-admin under shopper tenant | `policyDenied` code `unauthorized` (`unauthorized(requiredRole)`) | PermissionGateway.authorizeAdmin |
| Active tenant has no registered profile | `notFound` code `profile_missing` | PermissionGateway.authorizeAdmin |
| Unknown tenant on switch | `boundaryViolation` naming the tenant | ProfileSwitchService.switchTo |
| Session store failure | the store's typed `AppFailure` | ShopperSessionService |
| Bucket unreachable | `storage` | MediaBucketPort |
| Object missing from the bucket | `notFound` | MediaBucketPort.download |
| Malformed CSV row | recorded in the import report's `errors`, not a failure | CatalogCsvImporter |
| Missing variant during merge | recorded, not a failure (dropped) | CartMergeService |

## Store contracts

- One `ZfaStore` namespace per `ProfileTenant.storeNamespace`.
- WAL entries carry an idempotency key; replay must skip completed keys.
- The outbox retains failed media operations, drains on success, and its drain
  report carries the last failure that kept a record pending.
