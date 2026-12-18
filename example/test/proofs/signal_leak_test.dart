import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test('U14 the leak detector catches a deliberately leaked subscription', () async {
    final detector = ZfaSignalLeakDetector();
    final leaked = Object(); // still strongly held below: a leaked subscription
    detector.watch(leaked);

    final report = await detector.verify(() async {});

    expect(report.watchedCount, 1);
    expect(report.retained, contains(0));
  });

  test('U14 an unwatched node is not reported', () async {
    final detector = ZfaSignalLeakDetector();
    final node = Object();
    detector.watch(node);
    detector.unwatch(node);

    final report = await detector.verify(() async {});

    expect(report.watchedCount, 0);
    expect(report.retained, isEmpty);
  });
}
