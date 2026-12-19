---
feature: 005-ai-sdui-studio
verdict: PASS_WITH_GAPS
standard: tdd-test-quality-rubric.md
verified_at: deb5171ac2544be1daf44a804d9b8de5d9d87976
behaviors: 67
proven: 67
likely: 0
test_after: 0
no_test: 0
high_smells: 0
criteria_total: 23 # A1-A23 map 1:1 to the spec's acceptance scenarios
criteria_covered: 23 # every acceptance scenario has a PROVEN behavior
mutation_score: unmeasured # no mutation command in the tdd profile; 2 deliberate mutants sampled, 2 caught
mutants_survived: 0 # of the 2 sampled
suite: not run (auditor does not run the suite) # example suite green at 320 tests on 21d3e16, recorded not re-run
---

# TDD Verification: 005-ai-sdui-studio

**Verdict: PASS_WITH_GAPS.** The gaps it passes with: mutation is unmeasured by
the auditor (the tdd profile declares no mutation command; a 2-mutant manual
sample was caught), the auditor does not execute the suite, and the example
coverage floor carries a dated waiver (see § Waivers).

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | PROVEN | The concierge proposes only in-stock matches under the limit (US1 s1) |
| A2 | PROVEN | An approved proposal adds exactly that product once (US1 s2) |
| A3 | PROVEN | A rejected proposal leaves the cart unchanged and is recorded (US1 s3) |
| A4 | PROVEN | The inspector lists every tool call with input and outcome (US1 s4) |
| A5 | PROVEN | The copywriter draft mentions both products (US2 s1) |
| A6 | PROVEN | Two runs on the same cassette are identical (US2 s2) |
| A7 | PROVEN | An unpublished draft leaves the catalog unchanged (US2 s3) |
| A8 | PROVEN | A receipt scan shows the total and offers it to the claim form (US3 s1) |
| A9 | PROVEN | A barcode scan opens the matching product (US3 s2) |
| A10 | PROVEN | An unreadable scan is a typed failure, not a crash (US3 s3) |
| A11 | PROVEN | HTML import keeps the table text and drops scripts (US4 s1) |
| A12 | PROVEN | A malformed document is a typed failure (US4 s2) |
| A13 | PROVEN | A tier-discount rule returns the discounted total (US5 s1) |
| A14 | PROVEN | A regional VAT rule matches the region's rate (US5 s2) |
| A15 | PROVEN | A non-terminating rule is stopped at the bound with a typed failure (US5 s3) |
| A16 | PROVEN | Editing one node validates and previews the change (US6 s1) |
| A17 | PROVEN | An invalid document reports the path and keeps the last valid tree (US6 s2) |
| A18 | PROVEN | A rule snippet edit recomputes the promo preview (US6 s3) |
| A19 | PROVEN | Listing orders prints each id and total (US7 s1) |
| A20 | PROVEN | Flipping a flag is seen by the shared service instance (US7 s2) |
| A21 | PROVEN | Console queue depths equal store depths (US7 s3) |
| A22 | PROVEN | The mock agent returns a deterministic competitor price (US8 s1) |
| A23 | PROVEN | An agent failure is a typed failure (US8 s2) |
| U1 | PROVEN | An agent failure names the cassette or tool |
| U2 | PROVEN | A sandbox timeout names the rule |
| U3 | PROVEN | A studio validation failure carries the offending path |
| U4 | PROVEN | A scan failure names the scan kind |
| U5 | PROVEN | The same prompt on the same cassette yields the same turn |
| U6 | PROVEN | A missing cassette is a typed transport failure |
| U7 | PROVEN | A tool call is proposed, never executed, before approval |
| U8 | PROVEN | The cost cap refuses a call that would exceed it, before execution |
| U9 | PROVEN | The scrubber removes the secret but keeps SKUs and order ids |
| U10 | PROVEN | The market context reaches the agent request |
| U11 | PROVEN | Approving a proposal adds its product exactly once |
| U12 | PROVEN | A second approval of the same call is a no-op |
| U13 | PROVEN | Rejecting leaves the cart unchanged |
| U14 | PROVEN | A stock change before execution fails the add with a typed result |
| U15 | PROVEN | The transcript records the rejection |
| U16 | PROVEN | Every executed tool call appears with its input and outcome |
| U17 | PROVEN | A refused call appears with the refusal reason |
| U18 | PROVEN | The draft names both selected products |
| U19 | PROVEN | Two runs on the same cassette are byte-identical |
| U20 | PROVEN | Drafting alone never writes to the catalog |
| U21 | PROVEN | A receipt fixture parses its total |
| U22 | PROVEN | A gift-card fixture parses its code |
| U23 | PROVEN | A barcode fixture parses its SKU |
| U24 | PROVEN | A known SKU resolves to the catalog product |
| U25 | PROVEN | An unreadable fixture is a typed failure naming the scan kind |
| U26 | PROVEN | The spec table survives as Markdown |
| U27 | PROVEN | Script content is stripped |
| U28 | PROVEN | The conversion runs through the compute pool seam |
| U29 | PROVEN | Malformed HTML is a typed validation failure |
| U30 | PROVEN | The tier-discount rule computes the discounted total |
| U31 | PROVEN | The VAT rule applies the region's rate |
| U32 | PROVEN | A non-terminating rule is torn down at the bound with a typed timeout |
| U33 | PROVEN | A host function outside the allow-list is refused |
| U34 | PROVEN | A valid edit updates the preview tree |
| U35 | PROVEN | An invalid edit keeps the last valid tree and reports the path |
| U36 | PROVEN | A one-node edit diffs exactly that node by stable id |
| U37 | PROVEN | A rule snippet edit recomputes the promo preview |
| U38 | PROVEN | The draft survives a restart |
| U39 | PROVEN | Listing orders prints id and total per order |
| U40 | PROVEN | Flipping a flag is visible to the shared service instance |
| U41 | PROVEN | Queue depths printed equal the stores' depths |
| U42 | PROVEN | The competitor price is deterministic |
| U43 | PROVEN | An agent failure is a typed transport failure |
| U44 | PROVEN | Each agent/scan/ffi/sandbox/studio operation emits a span with a status |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| 1 | LOW | U6 has no tasks.md task | specs/005-ai-sdui-studio/tasks.md |

## Mutation results

Scope: 137 source file(s).
Measured: false.

No mutants recorded by a tool. Manual sample (2026-12-19, this round): 2
mutants on the files these fixes touched - the cost-cap guard in
`agent_governance.dart` removed, and `tracedResultSync` ending every span
`ok` in `telemetry.dart`. Both were caught by the governance span/limit
tests; both files were restored.

## Traceability

Criteria total: 23. Covered: 23. Each A1-A23 row above is the acceptance
scenario of the same number in `spec.md`.

## Waivers

- **2026-12-19 - example coverage floor.** `cd example && zci coverage`
  reports 1364/1382 executable lines (98.70%) against the 100% floor. The
  residual 18 lines are defensive or host-only paths with no reachable
  production path: the unseeded-market price fallbacks in `app.dart` (the
  six-market selector only offers seeded currencies), snackbar-only widget
  paths, the generated data source's `_snapshot` catch, and the two host
  exception catches in `AgentGateway`. Waived for this PR per the review's
  "close the residual 18 lines or record a dated waiver before merge"; the
  example suite stays green and the gap is tracked for follow-up.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
