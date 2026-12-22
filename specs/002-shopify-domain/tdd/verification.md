---
feature: 002-shopify-domain
verdict: FAIL
standard: tdd-test-quality-rubric.md
verified_at: 39f1b91
behaviors: 61
proven: 0
likely: 0
test_after: 17
no_test: 44
high_smells: 34
criteria_total: 0
criteria_covered: 0
mutation_score: unmeasured
mutants_survived: 0
suite: not run (auditor does not run the suite)
---

# TDD Verification: 002-shopify-domain

**Verdict: FAIL.** A1 is DONE with no red-phase entry.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | TEST_AFTER | Browsing a collection returns exactly its products in market money |
| A2 | TEST_AFTER | Search returns the matching product; a no-match term returns empty |
| A3 | TEST_AFTER | failure` state yields a typed AppFailure, never an uncaught exception |
| A4 | TEST_AFTER | timeout` state resolves to a timeout failure within the budget |
| A5 | TEST_AFTER | PDP lists every variant with stock; out-of-stock listed but not addable |
| A6 | TEST_AFTER | Adding a variant creates one line at quantity 1; total equals its price |
| A7 | TEST_AFTER | Adding the same variant twice yields quantity 2, no duplicate line |
| A8 | NO_TEST | Quantity 0 removes the line; a negative quantity is rejected typed |
| A9 | NO_TEST | A valid promo discounts exactly once; re-apply is a no-op |
| A10 | NO_TEST | An invalid promo leaves the cart unchanged with a typed failure |
| A11 | NO_TEST | A journaled cart mutation interrupted mid-flight recovers exactly once |
| A12 | TEST_AFTER | Beginning checkout snapshots the session and locks the cart |
| A13 | NO_TEST | Completing twice with one idempotency key yields exactly one order |
| A14 | NO_TEST | A crash after payment resumes to exactly one completed order |
| A15 | NO_TEST | A return claim attaches to its order and appears in history |
| A16 | NO_TEST | cancelled` mid-checkout aborts typed and the cart is unlockable |
| A17 | TEST_AFTER | USD→TRY switch preserves cart lines and re-renders TRY |
| A18 | NO_TEST | ar-AE`/`he-IL` render RTL with the market currency |
| A19 | NO_TEST | Switching profile never exposes the other profile's rows |
| A20 | NO_TEST | An offline wishlist toggle persists and drains through the outbox |
| A21 | NO_TEST | A support message appears in the thread stream with sender and time |
| A22 | NO_TEST | A stock mutation updates the ops view without manual refresh |
| U1 | TEST_AFTER | StoreProduct` equality keys on (sellerId, sku): same sku, different seller are distinct |
| U2 | TEST_AFTER | ProductVariant` identity is (sellerId, sku, variantId) |
| U3 | TEST_AFTER | CartLine` identity is (cartId, variantKey) |
| U4 | TEST_AFTER | CustomerProfile` identity is (tenantId, customerId) |
| U5 | TEST_AFTER | Every archetype round-trips its wire codec unchanged |
| U6 | TEST_AFTER | Malformed wire payloads yield `BoundaryErr`, never a throw |
| U7 | TEST_AFTER | Money fields are `ZfaMoney`; a raw double never enters a total |
| U8 | TEST_AFTER | Every command intent declares `replaySafe |
| U9 | NO_TEST | Replaying an applied intent is a no-op (digest match) |
| U10 | NO_TEST | A failed intent leaves the store unchanged |
| U11 | NO_TEST | Browse returns only the collection's products |
| U12 | NO_TEST | Browse with an unknown collection returns empty, not an error |
| U13 | NO_TEST | Search with an exact term returns one; no match returns empty |
| U14 | NO_TEST | bySlug` returns the product, or null for an unknown slug |
| U15 | NO_TEST | bySlug` is case-sensitive (boundary pinned both ways) |
| U16 | NO_TEST | Add creates a line at quantity 1 |
| U17 | NO_TEST | Add of the same variant increments quantity |
| U18 | NO_TEST | Quantity 0 removes the line |
| U19 | NO_TEST | A negative quantity is a typed rejection |
| U20 | NO_TEST | A valid promo applies exactly once |
| U21 | NO_TEST | An invalid promo is typed and leaves the cart unchanged |
| U22 | NO_TEST | Cart total equals the sum of its lines in the market currency |
| U23 | NO_TEST | A line whose variant disappeared degrades to unavailable, no crash |
| U24 | NO_TEST | Begin locks the cart |
| U25 | NO_TEST | Beginning twice is idempotent on the session |
| U26 | NO_TEST | Completing twice with one key yields one order |
| U27 | NO_TEST | Completing with a different key is a typed conflict |
| U28 | NO_TEST | Crash-resume between steps completes exactly once |
| U29 | NO_TEST | A cancelled checkout restores an unlockable cart |
| U30 | NO_TEST | A return claim attaches to its order |
| U31 | NO_TEST | Market switch preserves cart lines and quantities |
| U32 | NO_TEST | ar`/`he` markets are RTL, others LTR |
| U33 | NO_TEST | JPY formats with zero decimals (boundary of the minor-unit rule) |
| U34 | NO_TEST | A tenant-scoped query without a tenant fails closed |
| U35 | NO_TEST | Profile switch hides the other tenant's rows |
| U36 | NO_TEST | An offline wishlist toggle persists and drains on reconnect |
| U37 | NO_TEST | A support message appears in the stream with sender and timestamp |
| U38 | NO_TEST | A scenario flip mid-stream terminates the stream typed, never hangs |
| U39 | NO_TEST | A stock mutation is reflected in the ops query |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| 1 | HIGH | A1 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 2 | HIGH | A1 traces to a missing test | example/test/acceptance/catalog_acceptance_test.dart::A1: browsing a collection returns exactly its products |
| 3 | HIGH | A2 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 4 | HIGH | A2 traces to a missing test | example/test/acceptance/catalog_acceptance_test.dart::A2: a no-match search returns an empty result, never an error |
| 5 | HIGH | A3 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 6 | HIGH | A3 traces to a missing test | example/test/acceptance/catalog_acceptance_test.dart::A3: the failure state is a typed failure, not a crash |
| 7 | HIGH | A4 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 8 | HIGH | A4 traces to a missing test | example/test/acceptance/catalog_acceptance_test.dart::A4: the timeout state resolves to a timeout failure |
| 9 | HIGH | A5 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 10 | HIGH | A5 traces to a missing test | example/test/widget_test.dart::the product detail lists variants with stock badges |
| 11 | HIGH | A6 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 12 | HIGH | A6 traces to a missing test | example/test/widget_test.dart::adding a product twice yields quantity 2 and the doubled total |
| 13 | HIGH | A7 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 14 | HIGH | A7 traces to a missing test | example/test/widget_test.dart::adding a product twice yields quantity 2 and the doubled total |
| 15 | HIGH | A12 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 16 | HIGH | A12 traces to a missing test | example/test/widget_test.dart::checkout creates exactly one order and clears the cart |
| 17 | HIGH | A17 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 18 | HIGH | A17 traces to a missing test | example/test/widget_test.dart::the market switch preserves cart lines and re-prices them in TRY |
| 19 | HIGH | U1 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 20 | HIGH | U1 traces to a missing test | test/domain/store_product_identity_test.dart::StoreProduct equality keys on (sellerId, sku) |
| 21 | HIGH | U2 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 22 | HIGH | U2 traces to a missing test | test/domain/product_variant_identity_test.dart::ProductVariant equality keys on (sellerId, sku, variantId) |
| 23 | HIGH | U3 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 24 | HIGH | U3 traces to a missing test | test/domain/cart_line_identity_test.dart::CartLine equality keys on (cartId, variantKey) |
| 25 | HIGH | U4 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 26 | HIGH | U4 traces to a missing test | test/domain/customer_profile_identity_test.dart::CustomerProfile equality keys on (tenantId, customerId) |
| 27 | HIGH | U5 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 28 | HIGH | U5 traces to a missing test | test/domain/wire_roundtrip_test.dart::every archetype round-trips its wire codec unchanged |
| 29 | HIGH | U6 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 30 | HIGH | U6 traces to a missing test | test/domain/wire_roundtrip_test.dart::malformed wire payloads yield BoundaryErr, never a throw |
| 31 | HIGH | U7 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 32 | HIGH | U7 traces to a missing test | example/test/domain/money_field_test.dart::a raw double in a money field is a typed boundary error |
| 33 | HIGH | U8 is DONE with no red-phase entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 34 | HIGH | U8 traces to a missing test | test/domain/intent_replay_safe_test.dart::every command intent declares replaySafe |
| 35 | MED | A1 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 36 | MED | A2 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 37 | MED | A3 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 38 | MED | A4 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 39 | MED | A5 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 40 | MED | A6 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 41 | MED | A7 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 42 | MED | A8 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 43 | MED | A9 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 44 | MED | A10 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 45 | MED | A11 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 46 | MED | A12 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 47 | MED | A13 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 48 | MED | A14 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 49 | MED | A15 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 50 | MED | A16 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 51 | MED | A17 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 52 | MED | A18 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 53 | MED | A19 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 54 | MED | A20 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 55 | MED | A21 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 56 | MED | A22 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 57 | MED | U1 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 58 | MED | U2 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 59 | MED | U3 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 60 | MED | U4 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 61 | MED | U5 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 62 | MED | U6 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 63 | MED | U7 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 64 | MED | U8 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 65 | MED | U9 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 66 | MED | U10 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 67 | MED | U11 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 68 | MED | U12 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 69 | MED | U13 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 70 | MED | U14 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 71 | MED | U15 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 72 | MED | U16 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 73 | MED | U17 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 74 | MED | U18 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 75 | MED | U19 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 76 | MED | U20 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 77 | MED | U21 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 78 | MED | U22 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 79 | MED | U23 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 80 | MED | U24 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 81 | MED | U25 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 82 | MED | U26 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 83 | MED | U27 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 84 | MED | U28 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 85 | MED | U29 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 86 | MED | U30 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 87 | MED | U31 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 88 | MED | U32 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 89 | MED | U33 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 90 | MED | U34 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 91 | MED | U35 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 92 | MED | U36 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 93 | MED | U37 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 94 | MED | U38 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |
| 95 | MED | U39 has no cycle-log entry | /var/tmp/issue-96-30bf9430-5d2d-4d31-883c-c6528b741eb0/specs/002-shopify-domain/tdd/cycle-log.md |

## Mutation results

Scope: 191 source file(s).
Measured: false.

No mutants recorded.

## Traceability

Criteria total: 0. Covered: 0.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
