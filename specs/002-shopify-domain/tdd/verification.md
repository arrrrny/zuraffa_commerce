---
feature: 002-shopify-domain
verdict: PASS_WITH_GAPS
standard: tdd-test-quality-rubric.md
verified_at: 8806d97
behaviors: 61
proven: 53
likely: 4
test_after: 4
no_test: 0
high_smells: 0
criteria_total: 22
criteria_covered: 22
mutation_score: unmeasured
mutants_survived: 0
suite: not run (auditor does not run the suite)
---

# TDD Verification: 002-shopify-domain

**Verdict: PASS_WITH_GAPS.** no blocking findings; some evidence is weak.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | PROVEN | Browsing a collection returns exactly its products in market money |
| A2 | PROVEN | Search returns the matching product; a no-match term returns empty |
| A3 | PROVEN | `failure` state yields a typed AppFailure, never an uncaught exception |
| A4 | PROVEN | `timeout` state resolves to a timeout failure within the budget |
| A5 | PROVEN | PDP lists every variant with stock; out-of-stock listed but not addable |
| A6 | PROVEN | Adding a variant creates one line at quantity 1; total equals its price |
| A7 | PROVEN | Adding the same variant twice yields quantity 2, no duplicate line |
| A8 | PROVEN | Quantity 0 removes the line; a negative quantity is rejected typed |
| A9 | PROVEN | A valid promo discounts exactly once; re-apply is a no-op |
| A10 | PROVEN | An invalid promo leaves the cart unchanged with a typed failure |
| A11 | PROVEN | A journaled cart mutation interrupted mid-flight recovers exactly once |
| A12 | PROVEN | Beginning checkout snapshots the session and locks the cart |
| A13 | PROVEN | Completing twice with one idempotency key yields exactly one order |
| A14 | PROVEN | A crash after payment resumes to exactly one completed order |
| A15 | PROVEN | A return claim attaches to its order and appears in history |
| A16 | PROVEN | `cancelled` mid-checkout aborts typed and the cart is unlockable |
| A17 | PROVEN | USD→TRY switch preserves cart lines and re-renders TRY |
| A18 | PROVEN | `ar-AE`/`he-IL` render RTL with the market currency |
| A19 | PROVEN | Switching profile never exposes the other profile's rows |
| A20 | PROVEN | An offline wishlist toggle persists and drains through the outbox |
| A21 | PROVEN | A support message appears in the thread stream with sender and time |
| A22 | PROVEN | A stock mutation updates the ops view without manual refresh |
| U1 | LIKELY | `StoreProduct` equality keys on (sellerId, sku): same sku, different seller are distinct |
| U2 | LIKELY | `ProductVariant` identity is (sellerId, sku, variantId) |
| U3 | LIKELY | `CartLine` identity is (cartId, variantKey) |
| U4 | LIKELY | `CustomerProfile` identity is (tenantId, customerId) |
| U5 | TEST_AFTER | Every archetype round-trips its wire codec unchanged (characterization pin of generated output; the cycle log admits it was written after the code) |
| U6 | TEST_AFTER | Malformed wire payloads yield `BoundaryErr`, never a throw (characterization pin of generated output; the cycle log admits it was written after the code) |
| U7 | TEST_AFTER | Money fields are `ZfaMoney`; a raw double never enters a total (characterization pin of generated output; the cycle log admits it was written after the code) |
| U8 | TEST_AFTER | Every command intent declares `replaySafe` (characterization pin of generated output; the cycle log admits it was written after the code) |
| U9 | PROVEN | Replaying an applied intent is a no-op (digest match) |
| U10 | PROVEN | A failed intent leaves the store unchanged |
| U11 | PROVEN | Browse returns only the collection's products |
| U12 | PROVEN | Browse with an unknown collection returns empty, not an error |
| U13 | PROVEN | Search with an exact term returns one; no match returns empty |
| U14 | PROVEN | `bySlug` returns the product, or null for an unknown slug |
| U15 | PROVEN | `bySlug` is case-sensitive (boundary pinned both ways) |
| U16 | PROVEN | Add creates a line at quantity 1 |
| U17 | PROVEN | Add of the same variant increments quantity |
| U18 | PROVEN | Quantity 0 removes the line |
| U19 | PROVEN | A negative quantity is a typed rejection |
| U20 | PROVEN | A valid promo applies exactly once |
| U21 | PROVEN | An invalid promo is typed and leaves the cart unchanged |
| U22 | PROVEN | Cart total equals the sum of its lines in the market currency |
| U23 | PROVEN | A line whose variant disappeared degrades to unavailable, no crash |
| U24 | PROVEN | Begin locks the cart |
| U25 | PROVEN | Beginning twice is idempotent on the session |
| U26 | PROVEN | Completing twice with one key yields one order |
| U27 | PROVEN | Completing with a different key is a typed conflict |
| U28 | PROVEN | Crash-resume between steps completes exactly once |
| U29 | PROVEN | A cancelled checkout restores an unlockable cart |
| U30 | PROVEN | A return claim attaches to its order |
| U31 | PROVEN | Market switch preserves cart lines and quantities |
| U32 | PROVEN | `ar`/`he` markets are RTL, others LTR |
| U33 | PROVEN | JPY formats with zero decimals (boundary of the minor-unit rule) |
| U34 | PROVEN | A tenant-scoped query without a tenant fails closed |
| U35 | PROVEN | Profile switch hides the other tenant's rows |
| U36 | PROVEN | An offline wishlist toggle persists and drains on reconnect |
| U37 | PROVEN | A support message appears in the stream with sender and timestamp |
| U38 | PROVEN | A scenario flip mid-stream terminates the stream typed, never hangs |
| U39 | PROVEN | A stock mutation is reflected in the ops query |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| - | - | none | - |

## Mutation results

Scope: skipped (quick).
Measured: false.

No mutants recorded.

## Traceability

Criteria total: 22 (the A1-A22 acceptance scenarios in `test-list.md`). Covered: 22 (each is PROVEN above and names an existing test file).

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
