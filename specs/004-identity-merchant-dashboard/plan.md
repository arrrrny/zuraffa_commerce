# Implementation Plan: ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard

**Branch**: `004-identity-merchant-dashboard` | **Date**: 2026-12-18 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/004-identity-merchant-dashboard/spec.md`

## Summary

Extend the `zuraffa_commerce` umbrella's rich Shopify-like example with Phase 4 of `IMPLEMENTATION_PLAN.md`: identity and multi-profile sessions (guest-cart merge, shopper/admin tenant switch), durable local storage plus mock-first MinIO media, permissions/notifications/messaging/file-picking seams, and the merchant operations dashboard with observability. New domain archetypes and use cases are generated with `zorphy`/`zfa` per the constitution; every boundary returns typed `AppFailure`s; all flows run deterministically against fakes over production-shaped ports.

## Technical Context

**Language/Version**: Dart `^3.14.0`; Flutter `>=3.50.0` (example app)

**Primary Dependencies**: the umbrella's existing fleet v8 packages - `zuraffa_core` (stores, `ZfaReactionBus`, services), `zuraffa_auth`, `zuraffa_session`, `zuraffa_storage` (durable store + MinIO client), `zuraffa_minio`, `zuraffa_permissions`, `zuraffa_notifications`, `zuraffa_messaging`, `zuraffa_file_picker`, `zuraffa_observability`, `zuraffa_dashboard`, plus `zuraffa_vendure` fake GraphQL and `zorphy_annotation`. No new external dependency is required for this feature.

**Storage**: `zuraffa_storage` durable store adapter (device persistence) with `InMemoryPersistenceAdapter` and `FaultInjectingStoreAdapter` in tests; `MinioClient` in mock-first mode for media.

**Testing**: `flutter test` in `example/`; `dart test` at the root; `zfa tdd verify`; `zuraffa_mutation_gate`; X-Ray E2E probe assertions.

**Target Platform**: macOS desktop Flutter example; pure-Dart umbrella package tests.

**Project Type**: library (umbrella) + example Flutter app.

**Performance Goals**: deterministic and offline - every flow completes against fakes with bounded futures; no network calls.

**Constraints**: zero go_router/get_it/provider/hive_ce/json_serializable/inappwebview; 100% generated domain/use cases; typed failures at every boundary; mock-first.

**Scale/Scope**: 5 user stories (2 P1, 2 P2, 1 P3), 15 functional requirements, 8 archetypes, ~12 ports/adapters, 4 new surfaces in the example shell.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Zero legacy dependencies** - PASS: only fleet packages from the umbrella; no new dependency added.
- **100% zorphy/zfa generation for domain & use cases** - PASS: archetypes via `zorphy create` + `zorphy build`; use cases via `zfa make`; no hand-written entity or use case.
- **Navigator 2.0 routing / compile-time DI** - PASS: new destinations register through the generated route table; composition stays constructor-injected.
- **Single-registry hygiene** - PASS: nothing to add to `pubspec.yaml`.
- **Mock-first Vendure** - PASS: media/auth/permission fakes over ports; the GraphQL fake stays the transport.
- **TDD, coverage, mutation, X-Ray** - PASS: each behavior lands red→green with evidence; the audit runs mutation and X-Ray checks.
- **Typed failures** - PASS: `AppFailure` variants (permission, authorization, storage, transport, validation) at every port boundary.
- **Branch convention** - PASS: `004-identity-merchant-dashboard` → PR → `master`.

No violations. Complexity Tracking is empty.

## Project Structure

### Documentation (this feature)

```text
specs/004-identity-merchant-dashboard/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
│   └── public-api.md
├── tasks.md             # Phase 2 output (speckit-tasks)
└── tdd/                 # test-list.md, cycle-log.md, verification.md
```

### Source Code (repository root)

```text
lib/                                # umbrella package (unchanged barrels)
example/lib/src/
├── domain/                         # zorphy-generated archetypes + intents
│   ├── customer_session/           # CustomerSession (profileTenantId)
│   ├── profile_tenant/             # ProfileTenant (tenantId) shopper|admin
│   ├── cart_merge_record/          # CartMergeRecord (guestSessionId)
│   ├── media_asset/                # MediaAsset (bucket, objectKey)
│   ├── notification_item/          # NotificationItem (notificationId) shipment|backInStock
│   ├── support_message/            # SupportMessage (threadId, messageId)
│   ├── dashboard_snapshot/         # DashboardSnapshot
│   └── diagnostic_export/          # DiagnosticExport
├── application/
│   ├── identity/                   # auth gateway, profile switch service, cart merge
│   ├── media/                      # upload/download orchestration
│   ├── operations/                 # dashboard aggregation, diagnostic export
│   └── support/                    # messaging thread service
├── infrastructure/
│   ├── auth/                       # zuraffa_auth adapter + fake provider
│   ├── session/                    # zuraffa_session adapter
│   ├── storage/                    # zuraffa_storage durable store wiring
│   ├── media/                      # MinioClient mock-first bucket port
│   ├── permissions/                # zuraffa_permissions RBAC + OS request fake
│   ├── notifications/              # zuraffa_notifications inbox + tap router
│   ├── messaging/                  # zuraffa_messaging transport + reaction bus
│   ├── files/                      # zuraffa_file_picker adapter + CSV importer
│   └── telemetry/                  # zuraffa_observability spans + redaction
└── presentation/
    ├── account/                    # sign-in, profile switch
    ├── notifications/              # notification center
    ├── support/                    # buyer ↔ support chat
    └── dashboard/                  # merchant operations dashboard tab
example/test/                       # mirrors the tree: unit + widget + acceptance
```

**Structure Decision**: the example app carries the feature (same decision as ZC-002/003 - `zfa` resolves entities only under the app's own `lib/`); the umbrella package only gains exports if a new port must be shared, which this design avoids.

## Complexity Tracking

No constitution violations - table intentionally empty.
