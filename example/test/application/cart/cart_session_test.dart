import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_commerce_example/src/application/cart/cart_session.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/monetization.dart';

/// Covers the [CartSession] constructor default-journal initializer
/// (`cart_session.dart:24`) — issue #176 coverage.
void main() {
  final ctx = ZfaContext.root();

  group('CartSession construction', () {
    test('defaults its journal when none is supplied', () {
      final session = CartSession(
        monetization: MonetizationService.demo(context: ctx).valueOrNull!,
        ctx: ctx,
      );
      expect(session.lines, isEmpty);
      expect(session.checkout, isNull);
    });

    test('accepts an explicit journal', () {
      final session = CartSession(
        monetization: MonetizationService.demo(context: ctx).valueOrNull!,
        ctx: ctx,
        journal: ZfaWalJournal(InMemoryJournalStorage()),
      );
      expect(session.lines, isEmpty);
      expect(session.checkout, isNull);
    });
  });
}