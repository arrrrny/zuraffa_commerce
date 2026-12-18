---
feature: 004-identity-merchant-dashboard
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: 9cd9342
behaviors: 84
proven: 63
likely: 0
test_after: 21
no_test: 0
high_smells: 0
criteria_total: 21
criteria_covered: 21
mutation_score: null # no mutation tool in the profile; 3 deliberate mutants sampled, 3 caught
mutants_survived: 0 # of the 3 sampled
suite: 174 passed, 0 failed, 1m36s
---

# TDD Verification: ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard

**Verdict: FAIL.** The unit loop is disciplined, but the 21 acceptance behaviors were written
test-after (no red recorded), which the rubric treats as a blocking condition.

This audit was not independent: it was run by the same session that wrote the tests, so every
file was judged from its on-disk content and every smell was checked against the catalogue
mechanically rather than from memory.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| U1-U4 | PROVEN | cycle 1 red recorded (4 failures); `799ef82` adds test and source together |
| U5-U7 | PROVEN | cycle 2 red recorded; `8e73ce7` |
| U8-U14 | PROVEN | cycle 3 red recorded (7 failures); `18ff0fd` |
| U15-U18 | PROVEN | cycle 4 red recorded; `92efff6` |
| U19-U22 | PROVEN | cycle 5 red recorded; `7de9b13` |
| U23-U27 | PROVEN | cycle 6 red recorded; `f58e782` |
| U28-U31 | PROVEN | cycle 7 red recorded (two red runs); `76d5e2c` |
| U32-U36 | PROVEN | cycle 8 red recorded; `554e4f5` |
| U37-U38 | PROVEN | cycle 9 red recorded; `12c7da3` |
| U39-U42 | PROVEN | cycle 10 red recorded; `a1e21e6` |
| U43-U46 | PROVEN | cycle 11 red recorded; `8592f11` |
| U47-U50 | PROVEN | cycle 12 red recorded; `ba51f7c` |
| U51-U53 | PROVEN | cycle 13 red recorded; `4f37cf7` |
| U54-U58 | PROVEN | cycle 14 red recorded; `614e272` |
| U59-U63 | PROVEN | cycle 15 red recorded; `49eab74` |
| A1-A4 | TEST_AFTER | no red recorded; `d9e893c` written after the services |
| A5-A7, A18-A19 | TEST_AFTER | no red recorded; `9cd9342` |
| A8-A11 | TEST_AFTER | no red recorded; `d9e893c` |
| A12, A17 | TEST_AFTER | waived in the cycle log; `df38e89` |
| A13-A16 | TEST_AFTER | no red recorded; `d9e893c` |
| A20-A21 | TEST_AFTER | no red recorded; `6284559` |

Existing tests changed by the feature: five `SupportMessage` call sites gained the required
`reactions` field (a compile-driven update, not a weakened assertion), and the pool's `65d93d4`
re-pinned outbox tests to the richer `MediaDrainReport` type while adding assertions. No test
was skipped, removed, or loosened.

`tasks.md` cross-check: no task is ticked whose behavior is not DONE; T024, T030, T040 and T045
stay open because their UI half is not built, even though their behavior markers are DONE.

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| 1 | HIGH | The 21 acceptance behaviors have no recorded red - the acceptance layer is test-after (waiver only for A12/A17) | `tdd/cycle-log.md` acceptance slices; `identity_merge_acceptance_test.dart` etc. |
| 2 | MED | Sleepy test: a fixed 20ms delay stands in for a condition | `example/test/application/identity/cart_merge_test.dart:133` |
| 3 | MED | Loop-driven assertions: a failure does not say which state broke | `example/test/application/operations/dashboard_service_test.dart:70`, `example/test/infrastructure/permissions/permission_gateway_test.dart:77` |
| 4 | MED | Magic values: unexplained PDF bytes | `example/test/application/media/invoice_service_test.dart:10` |
| 5 | MED | Redundant acceptance: A5-A7 pinned twice at the same level (widget journey and composed service) | `example/test/acceptance/identity_acceptance_test.dart`, `merchant_ops_acceptance_test.dart` |
| 6 | LOW | Duplicated setup: `rootStore`/adapter factories repeated across acceptance files | `example/test/acceptance/*_test.dart` |

## Mutation results

No mutation tool in the profile (`mutation: null`). Deliberate mutants on 3 of 84 sampled
behaviors (the highest-risk ones: cart merge, notification routing, WAL replay):

| Mutant | Behavior | Survived | Judgment |
| ------ | -------- | -------- | -------- |
| `cart_merge_service.dart` sum → existing quantity | U9 | No | Caught by U9 |
| `notification_center.dart` consumed guard removed | U41 | No | Caught by U41 |
| `checkout_journal.dart` completed skip removed | U30 | No | Caught by U30 |

Every mutant was restored and the tree verified clean afterwards.

## Traceability

| Criterion | Tests | End to end |
| --------- | ----- | ---------- |
| A1-A3 | `identity_merge_acceptance_test.dart` | Yes (composed services) |
| A4 | `identity_merge_acceptance_test.dart` | Yes (restart over stores) |
| A5-A7, A18-A19 | `merchant_ops_acceptance_test.dart` | Yes (composed services) |
| A8-A11 | `persistence_media_acceptance_test.dart` | Yes (composed services) |
| A12, A17 | `identity_acceptance_test.dart` | Yes (widget, real app) |
| A13-A16 | `platform_seams_acceptance_test.dart` | Yes (composed services) |
| A20-A21 | `operations_acceptance_test.dart` | Yes (composed services) |

Untested criteria: none. Tests tracing to nothing: none.

## What was not audited

- Mutation was sampled (3 behaviors), not exhausted: the profile has no mutation tool.
- Coverage numbers were not collected in this audit.
- Performance and load behavior: no criterion, no test, not assessed.
- The umbrella root suite was not re-run during the audit (last green at `fde5662`).
- Only the pool's `65d93d4` was read for test weakening; its full behavior change was not re-derived.
