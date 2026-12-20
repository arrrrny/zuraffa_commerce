import 'package:test/test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart' show ZfaVirtualClock;

void main() {
  test('C1 the umbrella exports a flight recorder whose bundle redacts a '
      'sensitive payload', () {
    final recorder = ZfaFlightRecorder(
      clock: ZfaVirtualClock.atEpoch(DateTime.utc(2026, 12, 19)),
      maxEntries: 8,
      maxBytes: 8192,
    );

    recorder.recordBootMilestone(
      'boot',
      traceId: 'trace-1',
      data: <String, Object?>{'apiKey': 'super-secret', 'orderId': 'o-1'},
    );
    recorder.recordConnectivity(ZfaConnectivityState.wifi);

    final bundle = recorder.export(
      appVersion: '8.0.0-dev.51',
      bootId: 'boot-1',
    );
    final json = bundle.toTraceJson();

    expect(bundle.records, hasLength(2));
    expect(bundle.connectivity, 'wifi');
    expect(json, contains('trace-1'));
    expect(json, contains('o-1'));
    expect(json, isNot(contains('super-secret')));
    expect(json, contains(zfaRedactedMarker));
  });
}
