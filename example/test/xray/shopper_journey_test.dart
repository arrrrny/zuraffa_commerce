import 'package:flutter_test/flutter_test.dart';

import 'journeys/shopper_journey.dart';
import 'support.dart';

void main() {
  testWidgets('A1-A4 the shopper journey asserts the same state in the '
      'Flutter host', (tester) async {
    await ShopperJourney().run(FlutterJourneyHost(tester));
  });

  test('A1-A4 the shopper journey runs headless in the VM host', () async {
    await ShopperJourney().run(
      VmJourneyHost(initialStore: <String, Object?>{}),
    );
  });
}
