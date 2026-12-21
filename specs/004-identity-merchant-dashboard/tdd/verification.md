---
feature: 004-identity-merchant-dashboard
verdict: PASS_WITH_GAPS
standard: tdd-test-quality-rubric.md
verified_at: 6765bdc
behaviors: 95
proven: 95
likely: 0
test_after: 0
no_test: 0
high_smells: 0
criteria_total: 21
criteria_covered: 21
mutation_score: unmeasured
mutants_survived: 0
suite: not run (auditor does not run the suite)
---

# TDD Verification: 004-identity-merchant-dashboard

**Verdict: PASS_WITH_GAPS.** no blocking findings; some evidence is weak.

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
| S1 | PROVEN | The sign-in view shows the guest, signs in and signs out |
| S3 | PROVEN | The switcher activates a tenant and emits one event |
| S4 | PROVEN | The dashboard renders the snapshot, toggles a flag and lists the inspector entries |
| S5 | PROVEN | An uploaded gallery image is listed from the bucket |
| S6 | PROVEN | A cancelled pick uploads nothing |
| S7 | PROVEN | A bucket failure is shown as its typed message |
| S8 | PROVEN | A notification taps through once and is dismissable |
| S9 | PROVEN | Sending a message appends it and the support echo |
| S10 | PROVEN | An empty message sends nothing |
| S11 | PROVEN | A reopened support thread reloads its persisted backlog |
| S12 | PROVEN | A failed send keeps the draft, shows the failure and skips the echo |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| - | - | none | - |

## Mutation results

Scope: 191 source file(s).
Measured: false.

No mutants recorded.

## Traceability

Criteria total: 21. Covered: 21.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
