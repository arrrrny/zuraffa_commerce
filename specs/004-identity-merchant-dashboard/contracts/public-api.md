# Contracts: ZC-004

## Umbrella package contract

The `zuraffa_commerce` public surface must not change for this feature: the barrels (`zuraffa_commerce.dart`, `commerce.dart`, `ui.dart`, `plugins.dart`, `ai.dart`, `native.dart`, `testing.dart`) already export the ten fleet packages in scope. `api.txt` therefore stays byte-identical unless a shared port is added here - the plan avoids that.

## App-level ports (example app, composed by constructor injection)

Every method returns `Future<Result<T, AppFailure>>` or a typed value; no port throws.

```text
AuthGateway
  signIn({required String email}) -> Result<CustomerSession, AppFailure>
  signOut() -> Result<void, AppFailure>
  restore() -> Result<CustomerSession?, AppFailure>

ProfileSwitchService
  switchTo(String tenantId) -> Result<void, AppFailure>       // authorization checked
  activeTenant() -> ProfileTenant
  changes: Stream<ProfileTenant>

CartMergeService
  mergeGuestCart(String guestSessionId) -> Result<CartMergeRecord, AppFailure>

MediaBucketPort
  upload(MediaAsset asset, List<int> bytes) -> Result<MediaAsset, AppFailure>
  download(String bucket, String objectKey) -> Result<List<int>, AppFailure>
  list(String bucket, {String? prefix}) -> Result<List<String>, AppFailure>

PermissionGateway
  ensure(PermissionCapability capability) -> Result<PermissionOutcome, AppFailure>
  authorizeAdmin() -> Result<void, AppFailure>              // RBAC via zuraffa_permissions

NotificationCenterPort
  queue(NotificationKind kind, String targetRef, String title) -> Result<NotificationItem, AppFailure>
  tap(String notificationId) -> Result<NotificationItem, AppFailure>   // idempotent

SupportChatPort
  send(String threadId, String body) -> Result<SupportMessage, AppFailure>
  react(String threadId, String messageId, String emoji) -> Result<SupportMessage, AppFailure>
  messages(String threadId) -> Stream<SupportMessage>

FilePickPort
  pick(FilePickOptions options) -> Result<PickedFile?, AppFailure>

CatalogCsvImporter
  import(String csv) -> Result<CsvImportReport, AppFailure>  // per-row errors, valid rows imported

TelemetryPort
  span(String name) -> SpanHandle                            // zuraffa_observability seam
  exportDiagnostics() -> Result<DiagnosticExport, AppFailure>

DashboardServices
  snapshot() -> DashboardSnapshot
  toggleFlag(String flag) -> Result<bool, AppFailure>
```

## Typed failure map

| Failure | AppFailure variant | Source |
|---|---|---|
| OS permission denied/blocked | `permissionDenied(capability)` | PermissionGateway |
| Non-admin under shopper tenant | `unauthorized(requiredRole)` | ProfileSwitchService / authorizeAdmin |
| Bucket unreachable, quota exceeded | `storage(operation, cause)` | MediaBucketPort |
| GraphQL/network fake error | `transport(cause)` | vendure fake |
| Malformed CSV row | `validation(rowNumber, reason)` | CatalogCsvImporter |
| Missing variant during merge | recorded, not a failure (dropped) | CartMergeService |

## Store contracts

- One `ZfaStore` namespace per `ProfileTenant.storeNamespace`.
- WAL entries carry an idempotency key; replay must skip completed keys.
- The outbox retains failed media operations and drains on success.
