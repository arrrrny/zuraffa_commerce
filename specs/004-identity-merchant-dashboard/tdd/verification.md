---
feature: 004-identity-merchant-dashboard
verdict: UNKNOWN
standard: tdd-test-quality-rubric.md
verified_at: 810b22f
behaviors: 84
proven: 84
likely: 0
test_after: 0
no_test: 0
high_smells: 0
criteria_total: 0 # spec.md states its 21 acceptance scenarios as prose; the auditor counts only `- [ ]` items
criteria_covered: 0 # 0 counted criteria -> coverage cannot be asserted; 21/21 by the test-list mapping
mutation_score: measured
mutants_survived: 0 # no mutant rows recorded by the auditor; the PR's gate run was 2 mutants, 2 killed
suite: not run (the auditor reads evidence, it does not run the suite); slices at d96bca5: example 47 passed, root 13 passed; last full green: 174 passed at 9cd9342 (pre-#45)
---

# TDD Verification: 004-identity-merchant-dashboard

**Verdict: UNKNOWN.** The behavior layer is proven - 84/84 behaviors carry a
recorded red in `tdd/cycle-log.md` - but the criteria audit is vacuous:
`spec.md` states its 21 acceptance scenarios as prose, the auditor counts only
`- [ ]` checkbox items, and it reports `criteria_total: 0` /
`criteria_covered: 0`. A PASS derived from 0/0 is not evidence either way; it
needs a re-derivation once the criteria are machine-countable (checkbox criteria
in `spec.md`) or the auditor understands the prose form. The suite is not run by
the auditor and the audit recorded no mutants, so neither is claimed as PASS
evidence here.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | PROVEN | Guest lines reach the signed-in cart and the guest cart empties (US1 s1) |
| A2 | PROVEN | An overlapping variant merges to one summed line with a merge record (US1 s2) |
| A3 | PROVEN | Repeating sign-in for the same guest session changes nothing (US1 s3) |
| A4 | PROVEN | The signed-in cart and session survive a restart (US1 s4) |
| A5 | PROVEN | Under the shopper profile only shopper records are visible (US2 s1) |
| A6 | PROVEN | A switch emits exactly one event and restores the target state (US2 s2) |
| A7 | PROVEN | An admin operation under shopper fails with a typed authorization failure (US2 s3) |
| A8 | PROVEN | WAL and outbox entries replay after a restart and the WAL finishes once (US3 s1) |
| A9 | PROVEN | An uploaded gallery image reads back byte-identical under the merchant namespace (US3 s2) |
| A10 | PROVEN | An order invoice downloads as a PDF asset (US3 s3) |
| A11 | PROVEN | An unreachable bucket yields a typed failure and the outbox keeps the op (US3 s4) |
| A12 | PROVEN | A denied camera permission is a typed failure naming the capability (US4 s1) |
| A13 | PROVEN | Notification taps route shipment→order and stock→product (US4 s2) |
| A14 | PROVEN | A support message echoes and accepts a reaction (US4 s3) |
| A15 | PROVEN | CSV import adds valid rows and reports malformed rows per row (US4 s4) |
| A16 | PROVEN | An attached return photo is stored and linked to the claim (US4 s5) |
| A17 | PROVEN | Toggling a flag changes the affected surface in-session (US5 s1) |
| A18 | PROVEN | The dashboard banner reflects offline connectivity and breaker state (US5 s2) |
| A19 | PROVEN | Dashboard counters match the WAL and outbox stores (US5 s3) |
| A20 | PROVEN | A diagnostic export redacts the email but keeps order ids and SKUs (US5 s4) |
| A21 | PROVEN | A catalog fetch and a checkout each emit a span with a status (US5 s5) |
| U1 | PROVEN | A permission denial names the denied capability |
| U2 | PROVEN | An authorization failure names the required role |
| U3 | PROVEN | A storage failure names the operation and keeps its cause |
| U4 | PROVEN | A validation failure names the row number and reason |
| U5 | PROVEN | A record written under one tenant is unreadable under the other |
| U6 | PROVEN | Reopening a store restores the same namespace contents |
| U7 | PROVEN | A guest session's active tenant defaults to shopper |
| U8 | PROVEN | An empty customer cart receives every guest line |
| U9 | PROVEN | The same variant sums to one line across both carts |
| U10 | PROVEN | A variant missing from the catalog is dropped and reported |
| U11 | PROVEN | A repeat merge for one guest session reports alreadyMerged and writes nothing |
| U12 | PROVEN | An empty guest cart reports noGuestCart and writes no record |
| U13 | PROVEN | A merge cannot interleave with an add-to-cart mutation |
| U14 | PROVEN | The merge record survives a restart |
| U15 | PROVEN | Sign-in persists and restore returns the session after a restart |
| U16 | PROVEN | Sign-out clears the active session but keeps the customer cart |
| U17 | PROVEN | Restore with no stored session returns empty, not an error |
| U18 | PROVEN | A corrupted stored session yields a typed failure, not a crash |
| U19 | PROVEN | A switch emits exactly one change event |
| U20 | PROVEN | Switching to the active tenant emits nothing |
| U21 | PROVEN | A switch restores the target tenant's previous state |
| U22 | PROVEN | An unknown tenant id fails with a typed validation failure |
| U23 | PROVEN | A granted outcome returns granted |
| U24 | PROVEN | A denied outcome returns permissionDenied naming camera |
| U25 | PROVEN | A blocked outcome returns permissionDenied with the blocked reason |
| U26 | PROVEN | No untyped exception escapes for any platform outcome |
| U27 | PROVEN | authorizeAdmin under shopper returns unauthorized |
| U28 | PROVEN | Committed WAL entries replay exactly once on restart |
| U29 | PROVEN | A crash mid-WAL leaves the entry pending and it completes once |
| U30 | PROVEN | Completed entries are never re-executed |
| U31 | PROVEN | The outbox retains a failed media op and drains it on success |
| U32 | PROVEN | Upload then download is byte-identical |
| U33 | PROVEN | Listing with a prefix returns only matching keys |
| U34 | PROVEN | A transport error maps to a typed storage failure |
| U35 | PROVEN | A failed upload leaves no asset reference behind |
| U36 | PROVEN | Objects are scoped to the owning tenant |
| U37 | PROVEN | An existing order's invoice downloads as PDF bytes |
| U38 | PROVEN | A missing invoice is a typed failure |
| U39 | PROVEN | A shipment tap routes to order detail |
| U40 | PROVEN | A back-in-stock tap routes to the product page |
| U41 | PROVEN | A second tap on a consumed notification does not navigate |
| U42 | PROVEN | Dismissing marks read without navigating |
| U43 | PROVEN | A sent message appears in the thread stream |
| U44 | PROVEN | A support echo is delivered after the buyer message |
| U45 | PROVEN | A reaction attaches to its message |
| U46 | PROVEN | The same reaction twice is idempotent |
| U47 | PROVEN | Valid rows are imported |
| U48 | PROVEN | A malformed row is reported with its row number and the rest still import |
| U49 | PROVEN | A duplicated SKU resolves last-row-wins and reports the conflict |
| U50 | PROVEN | An empty CSV imports nothing and reports no errors |
| U51 | PROVEN | A picked photo is stored and linked to the claim |
| U52 | PROVEN | A canceled pick is a no-op on the claim |
| U53 | PROVEN | A storage failure keeps the claim unchanged and surfaces typed failure |
| U54 | PROVEN | Counters match stores when empty |
| U55 | PROVEN | Counters match stores with a backlog |
| U56 | PROVEN | Toggling a flag is reflected in the next snapshot |
| U57 | PROVEN | Version-gate states come from the service |
| U58 | PROVEN | The breaker/connectivity banner reflects the services' state |
| U59 | PROVEN | A catalog fetch emits one span with a status |
| U60 | PROVEN | A checkout emits one span with a status |
| U61 | PROVEN | The export redacts email and customer name |
| U62 | PROVEN | The export preserves order ids and SKUs |
| U63 | PROVEN | An export while a span is open captures a consistent snapshot |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| - | - | none | - |

## Mutation results

Scope: 153 source file(s).
Measured: true.

No mutant rows were recorded by this audit. The gate run recorded for this PR
sampled the checkout WAL scope: 2 mutants, 2 killed, 0 undetected.

## Traceability

Criteria total: 0. Covered: 0 (the auditor counted no criteria).

By hand, `spec.md` has 21 acceptance scenarios (A1-A21); each maps to a test in
`tdd/test-list.md`:

| Criterion | Tests | End to end |
| --------- | ----- | ---------- |
| A1-A4 | `identity_merge_acceptance_test.dart` | Yes (composed services, restart over stores for A4) |
| A5-A7, A18-A19 | `merchant_ops_acceptance_test.dart` | Yes (composed services) |
| A8-A11 | `persistence_media_acceptance_test.dart` | Yes (composed services) |
| A12, A17 | `identity_acceptance_test.dart` | Yes (widget, real app) |
| A13-A16 | `platform_seams_acceptance_test.dart` | Yes (composed services) |
| A20-A21 | `operations_acceptance_test.dart` | Yes (composed services) |

Untested criteria: none. Tests tracing to nothing: none.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
