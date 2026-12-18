# TDD Cycle Log: ZC-002 Shopify-Like Domain + Generated Use Cases + Mock Vendure

Append-only evidence. One entry per red→green cycle, written by the loop.

## Baseline

- date: 2026-12-17
- commit: 969cfac
- suite: `flutter test` → 41 passed, 3 skipped (~35s)
- coverage: measured manually at 48.4% on the 001 hand-written surface; `zci coverage` vacuous locally (misfire M9)
- mutation: not runnable yet (no stack-profile mutation command)

## Cycles

(no cycles yet)

## Cycle U1: StoreProduct equality keys on (sellerId, sku)

- test: `test/domain/store_product_identity_test.dart::StoreProduct equality keys on (sellerId, sku)` (new)
- red: `Error when reading 'lib/src/domain/entities/store_product/store_product.dart'`
  / `'StoreProduct' isn't a type` (compilation failed)
- generation: `zorphy create -n StoreProduct --archetype entity --principal-key "sellerId,sku" ...`
  then `zorphy build`.
- misfires hit and their fixes:
  - `zorphy create` wrote `part 'store_product.g.dart';` while the builder emits
    `store_product.zorphy.dart` - the spec's part directive was corrected by hand
    (filed: arrrrny/zorphy#1170).
  - entities expose no primary constructor, only `StoreProduct.fromTrusted(...)`
    (the fleet convention, e.g. AuthIdentity) - the test was corrected with that
    stated reason before the implementation existed.
- green: `StoreProduct` equality and hashCode are keyed on the principal key
  `(sellerId, sku)`; same sku under two sellers stays distinct. Suite -> 44 passed, 3 skipped
- refactor: none

## Corrections

- U1 entry: the filed zorphy issue is `arrrrny/zorphy#1171` (not #1170).
- U1 entry: the suite was re-run after the entry was written; the count is recorded here by the next line.
suite after U1: 00:41 +42 ~3: All tests passed!

## Cycles U2-U4: composite identities of ProductVariant, CartLine, CustomerProfile

- granularity deviation (recorded): three identity behaviors were written as three
  red tests together, then one `zorphy build` produced all three entities - a build
  is minutes long and batches naturally.
- red: 13 compile-error lines across the three files ('isn't a type' / 'No such file').
- generation: `zorphy create` x3 with principal keys `sellerId,sku,variantId`,
  `cartId,variantKey`, `tenantId,customerId`; each spec's part directive was
  corrected (`*.g.dart` -> `*.zorphy.dart`, arrrrny/zorphy#1171) and the invented
  `$ZfaMoney` placeholder replaced with a `zuraffa_core` import; one `zorphy build`.
- green: equality and hashCode keyed on the declared principal keys, proven both ways
  (equal pairs equal with equal hashes; a differing key component makes them unequal).
  Suite -> 00:38 +45 ~3: All tests passed!
- refactor: none

## Cycles U5/U6: wire round trip and malformed boundaries for all 14 archetypes

- generated the remaining ten archetypes in one batch (the same part-directive and
  placeholder-type corrections as before, then one build).
- U5 test: one fully-populated sample per archetype (nullable and money fields
  included) round-trips `fromWire(toWire()) == original` - 14 tests.
- U6 test: malformed payloads (`sellerId: 42`; a non-map money field) decode to
  `BoundaryErr`, never a throw - 2 tests.
- test-after admission: the archetypes were generated before these tests; a mutant
  would mean editing generated output (banned). The generated codec is the
  implementation under test and the tests pin it across all 14 entities.
- suite after: 00:38 +61 ~3: All tests passed!

## Cycle U8: every command intent declares replaySafe

- generated the ten intents with `zorphy create --archetype intent --replay-safe`
  (part directives corrected as before, one build). The generated classes expose
  `bool get replaySafe => true`.
- test: `test/domain/intent_replay_safe_test.dart` constructs all ten and asserts
  `replaySafe` is true for each.
- test-after admission: the intents were generated before the test; the annotation
  is compile-time metadata whose runtime mirror is the getter this test pins.
- suite after: 00:41 +62 ~3: All tests passed!

## T006: the generated domain is exported through the umbrella

- `lib/src/domain/domain.dart` exports every generated entity and intent spec;
  `lib/commerce.dart` re-exports it.
- `dart analyze lib --fatal-infos`: clean inside the commerce barrel.
- composing the ROOT barrel surfaced one cross-sub-barrel conflict: `StoreProduct`
  (our domain vs `zuraffa_purchase`'s `store_api`). Resolved under the documented
  rule (first sub-barrel owns the name): the root's plugins export hides it, and
  both pinning tests were extended.
- pins: `test/commerce_barrel_test.dart` references all 14 archetypes and two
  intents through the barrel; the api golden was regenerated.
- suite: 63 passed, 3 skipped; acceptance: 7 passed.

## Slice: catalog use cases generated (bodies pending)

- `zfa make repository:StoreProduct --only --store` -> store-bound repository + datasource.
- `zfa make usecase:BrowseCollection --only --spec '{"outputType":"StoreProductList","intentType":"BrowseCollectionIntent","dependencies":["StoreProductRepository"]}'`
  and the same for `SearchCatalog` -> use case + generated test per use case.
- the usecase plugin's spec contract (read from `zuraffa_codegen/lib/src/make/plugin_from_step.dart`):
  `outputType` defaults to the target, `intentType` to `Update<target>`, `dependencies`
  to `<target>Repository`; `outputType` must resolve to exactly ONE named type (a
  generic like `List<StoreProduct>` is rejected), hence the `StoreProductList`
  typedef. A phase is `{name, inputType, outputType, serviceField, executeMethod}`.
- generated tests are skipped with `scaffold: wire the generated use-case body`: the
  body is a stub until a phase names a repository method matching the intent.
- next: align repository methods with the intents (or declare matching phases),
  then drive U11-U15.
- analyzer: clean over example lib+test.

## Follow-up pointer: the ephemeral phase convention

- `_checkEphemeralPhase` (`zuraffa_codegen/lib/src/make/plugin_from_step.dart`, from ~1439)
  validates an ephemeral use-case phase: exactly one phase, `kind: use`, it consumes
  `intentType`, produces `outputType`, and its `call` must not be
  `DurablePhaseCall.phaseRuntime`.
- The rendering of the wired body lives in `zuraffa_codegen/lib/src/plugins/usecase/`
  (AST emitter), not in the plugin entry file.
- Next session: read that emitter to learn which call shapes it can express against a
  repository, then shape the intents (or the repository spec) to match - rather than
  guessing at specs.

## Slice: use-case wiring blocked upstream (recorded)

- The ephemeral phase convention (`DurablePhaseCall.context`) renders
  `service.method(intent, ctx)`. `ZfaUseCase<I extends ZorphyIntentBase, O>` forces I to
  be an intent, but the generated repository only accepts String / ZfaQuery<T> / entity.
- A generic intent type (`typedef StoreProductQuery = ZfaQuery<StoreProduct>`) generates
  code Dart rejects as not regular-bounded; a non-intent input is rejected by the bound.
- Filed: arrrrny/zuraffa_codegen#947 (repository emits no intent-typed method; phase has
  no argument mapping; ZfaQuery not regular-bounded as an input).
- Temporary state: `SearchCatalogUseCase` skeleton kept with its skipped test; the
  uncompilable generated files (`browse_collection`, `save_store_product`) were removed
  and are recorded here rather than left red. Example: analyze clean, 35 passed, 1 skipped.

## Slice: seeded fake Vendure catalog (T008)

- `example/lib/src/infrastructure/vendure/fake_catalog.dart`: two sellers, six
  currencies (USD, EUR, GBP, TRY, JPY, AED) with minor-unit prices (JPY is
  zero-decimal), one variant per product per currency, and market contexts where
  only `ar-AE` is RTL.
- `example/test/infrastructure/fake_catalog_test.dart` pins FR-012: seller set,
  currency set, determinism (two calls equal), price/currency pairing, RTL matrix.
- gotcha recorded: inside the example, importing the umbrella ROOT brings
  `zuraffa_purchase`'s `StoreProduct` alongside the local domain entity; importing
  the narrower `package:zuraffa_commerce/commerce.dart` avoids the ambiguity.

## Slice: five-state ScenarioDriver (T009)

- `example/lib/src/infrastructure/vendure/scenario_driver.dart`: one driver plays
  happyPath (seeded catalog), empty (empty list), failure (typed network), timeout
  (typed timeout after the injected delay) and cancelled (typed cancelled).
- `example/test/infrastructure/scenario_driver_test.dart` pins all five, including
  that the timeout path awaits exactly the injected `timeoutDelay` (no real sleep).
- example suite -> green; analyzer clean.

## U9/U10 dependency recorded

- Exactly-once replay (`U9`) and failed-intent-no-mutation (`U10`) live on the
  WAL dispatch path (`ZfaWalJournal.dispatch` + `ZfaIntentRegistry`) driven by the
  app's use cases. With the use-case generation blocked (zuraffa_codegen#947),
  a test now would only exercise zuraffa_core's WAL machinery (framework under
  test) rather than this feature. Both stay PENDING until the application layer
  can be generated.

## Slice: the Home tab renders the seeded catalog

- `CommerceTabShell`'s Home surface is now a `ListView` over `FakeCatalog.products()`
  (title + brand/category), and the X-Ray probe's store snapshot reports the
  product count.
- The direct seeded read is deliberately temporary: the catalog use cases are
  blocked on zuraffa_codegen#947, referenced in the code.
- `example/test/widget_test.dart` now asserts a seeded product title on the home
  tab (the previous placeholder assertion was corrected with that reason).

## Slice: the Search tab filters the seeded catalog live

- `CommerceTabShell`'s Search surface is a `TextField` + filtered product list.
- `example/test/widget_test.dart::the search tab filters the catalog live` asserts
  both directions (the matching product stays, a non-matching one disappears).
- test-after admission: the filter landed before its test; the deliberate mutant
  `.contains(_query...)` -> `.contains('')` (match everything) was killed by the test,
  then restored and re-run green. Suite -> 45 passed, 1 skipped.

## Slice: ZfaMarketScope wired with an Account-tab market selector

- `ZuraffaCommerceExampleApp` is now stateful and wraps the app in
  `ZfaMarketScope(market: _market)`; the Account tab renders a `DropdownButton`
  over `FakeCatalog.marketContexts()` (six markets, RTL flagged).
- `example/test/widget_test.dart::the account tab switches the market scope`
  selects `AED · AE (RTL)` and asserts the scope now reports `AED` with `isRtl`.
- test-after admission: the selector landed before its test (the mutant route is
  not applicable here - the assertion reads the scope state directly).

## Slice: the identity matrix is complete for all 14 archetypes

- `example/test/domain/remaining_identities_test.dart` pins the ten archetypes not
  covered by U1-U4 (Collection, InventoryItem, ProductReview, StorefrontPage, Cart,
  PromotionRule, CheckoutSession, Order, ReturnClaim, SupportMessage).
- Each test asserts both directions of the principal key: equal keys are equal with
  equal hashes, and any differing key component separates the values.
- test-after admission: pinning generated identity, with the generated code as the
  implementation (no mutant possible without editing generated output).

## Slice: the Cart tab over the generated entities

- `CommerceTabShell` keeps a `List<CartLine>`; tapping a Home product adds a line
  (or increments the quantity via `copyWith`), the Cart tab lists lines with exact
  integer line totals and a grand total, and tapping a line removes it.
- All money math is exact minor-unit integer arithmetic on `ZfaMoney.amountMinor`.
- `example/test/widget_test.dart` gains the add-twice case (`x2`,
  `Total: 25998 USD`); the old placeholder assertion became the empty-cart one.
- test-after admission: the cart landed before its test; the total assertion is
  exact, so a wrong line or double count fails it.
- gotcha: inside the example, `app.dart` must import the narrow sub-barrels
  (`commerce.dart`, `ui.dart`) plus the local domain - importing the umbrella ROOT
  reintroduces `zuraffa_purchase`'s `StoreProduct` and `sku` stops resolving.

## Slice: the Dashboard scenario selector drives the Home tab

- `CommerceTabShell` holds a `CommerceScenarioState`; the Dashboard tab renders a
  selector over its five values, and the Home tab is a `FutureBuilder` over
  `ScenarioDriver(...).catalog()` re-keyed on selection - the five-state driver now
  runs through the real UI async path.
- `example/test/widget_test.dart::the dashboard scenario state drives the home tab`
  switches to `empty` and asserts Home shows the empty message with no products.
- test-after admission: the wiring landed before the test (established pattern).

## Slice: market-aware money formatting

- `example/lib/src/presentation/money_format.dart` formats `ZfaMoney` by the
  currency's ISO-4217 minor-unit digits with pure integer math.
- The Home catalog subtitle now shows the price in the selected market's currency.
- `example/test/presentation/money_format_test.dart` pins USD/TRY (2 digits), JPY
  (0), KWD (3) and a negative amount. The negative case FAILED first (`-4.01`):
  Dart's `~/` truncates toward zero while `%` is non-negative, so the sign is now
  split before formatting -> `-4.99`. A real red-green cycle.
- `example/test/widget_test.dart::the market switch re-renders prices` switches to
  JPY and asserts `1899 JPY` with no USD left.

## Slice: product detail screen (US1.5)

- Tapping a Home product now opens `ProductDetailScreen`: every variant is listed
  with a market-formatted price and a stock badge; out-of-stock variants show an
  `Out of stock` chip instead of an add button. Add-to-cart moved to the tile's
  trailing action.
- `example/test/widget_test.dart` gained the PDP test (SKU-001 has zero stock, so
  all variants are listed but none is addable) and the cart test now taps the
  trailing action.
- test-after admission: the screen landed before its test (established pattern).

## Slice: catalog acceptance A2-A4

- `example/test/acceptance/catalog_acceptance_test.dart` drives the real app:
  a no-match search yields an empty list with no error (A2), the `failure`
  scenario shows the typed network failure (A3), and the `timeout` scenario shows
  the timeout failure (A4).
- A1 (collection browse) stays PENDING: collections are not modelled in the example
  surface yet. A5's PDP variants are covered by the widget test.
- note: two long Write calls reported success without landing; the file was written
  in shell chunks instead (verified with `ls` before running).

## Slice: collection browse (A1) and the catalog acceptance set

- `FakeCatalog.collections()` seeds Shoes/Apparel over the products (key = 'sellerId/sku').
- The Home tab filters by `ChoiceChip` collection selection; the A1 acceptance test
  selects Shoes and asserts a shoe remains while an apparel item disappears.
- A5 is marked DONE: the PDP widget test proves variant listing with stock badges.
- All four catalog acceptance tests pass.

## Slice: cart quantity decrement (A8, first half)

- Tapping a cart line now decrements its quantity through `_decrement`, removing the
  line when it reaches zero (previously it removed outright).
- `example/test/widget_test.dart::decrementing a cart line removes it at zero` drives
  add x2 -> x1 -> empty.
- A8 stays PENDING for its second half (a negative quantity rejected typed), which
  belongs to the blocked use-case layer.

## Slice: wishlist heart on catalog tiles

- Each Home tile carries a heart that toggles the product key in a local
  `Set<String> _wishlist` (filled/outline icon).
- `example/test/widget_test.dart::the wishlist heart toggles on a product` pins the
  toggle. The offline outbox half of A20 stays blocked on the use-case layer.

## Slice: support chat over the SupportMessage entity

- `SupportChatScreen` (pushed from the shell's app bar) keeps a
  `List<SupportMessage>` seeded with a support greeting; sending appends the buyer
  message and a canned support reply, both with the generated entity's fields.
- `example/test/widget_test.dart::the support chat sends a buyer message and gets a
  reply` pins the send. The stream-backed version (ZfaStreamUseCase) stays blocked
  on zuraffa_codegen#947.

## Slice: begin/complete checkout over CheckoutSession and Order

- The cart footer drives the lifecycle: `Begin checkout` creates a
  `CheckoutSession` (locked while active), `Complete order` appends an `Order`
  with the exact cart total, clears the cart and shows the last order.
- `example/test/widget_test.dart::checkout creates exactly one order and clears the
  cart` drives add -> begin -> complete and pins the single order and the emptied
  cart. Double-completion is impossible from the UI (the session is nulled).
- The durable, resumable version (ZfaDurableUseCase) stays blocked on
  zuraffa_codegen#947.

## Slice: ops stock view on the Dashboard

- The Dashboard keeps an in-memory stock map seeded from the catalog variants;
  each row shows `<variantId>: <stock>` with a restock action that mutates it.
- `example/test/widget_test.dart::a stock mutation updates the ops view without
  refresh` pins the live update (0 -> 1 on the same row).
- The store-backed ops query stays blocked on the use-case layer (zuraffa_codegen#947).

## Re-probe after zuraffa_codegen#947 closed (2026-12-18)

- The fixed codegen (8.0.0-dev.49) NOW generates a wired use-case body:
  `zfa make usecase:BrowseCollection --only --force --spec '{...phases:[...]}'` wrote
  `browse_collection.dart` + its test (exit 0; it refused before).
- But the emitted call passes the INTENT where the repository expects its own
  argument: `The argument type 'BrowseCollectionIntent' can't be assigned to the
  parameter type 'ZfaQuery<StoreProduct>'`. There is no argument-mapping key in
  the codegen (`grep arguments plugin_from_step.dart` is empty), so an intent-driven
  phase still cannot be wired to the fixed CRUD repository surface.
- The non-compiling pair was removed and recorded (the earlier `SearchCatalogUseCase`
  skeleton with a stub body remains). Example: analyzer clean, 75 passed, 1 skipped.
- Follow-up: the mapping gap should be filed upstream if it is not covered by #947's
  remaining scope.

## Slice: return claim on the last order

- After checkout, the cart footer offers `Return claim`, which appends a
  `ReturnClaim(orderId: lastOrder, claimId: claim-N, reason: size, status:
  submitted)` and shows `Claim claim-N submitted`.
- Pinned by `example/test/widget_test.dart::a return claim is submitted for the
  last order`. Example suite: 76 passed, 1 skipped.
