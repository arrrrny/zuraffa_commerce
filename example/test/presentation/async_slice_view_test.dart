import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/presentation/pdp/async_slice_view.dart';

void main() {
  Widget host(AsyncSlice<String> slice) => MaterialApp(
    home: AsyncSliceView<String>(
      slice: slice,
      onReady: (data) => Text('ready:$data'),
      onFailed: (failure, stale) => Text('failed:${failure.message}:$stale'),
    ),
  );

  Future<void> expectSurface(
    WidgetTester tester,
    AsyncSlice<String> slice,
    String key,
  ) async {
    await tester.pumpWidget(host(slice));
    expect(find.byKey(ValueKey<String>(key)), findsOneWidget);
  }

  testWidgets('the five AsyncSlice variants map to distinct widgets', (
    tester,
  ) async {
    final failure = AppFailure.network(message: 'boom');

    await expectSurface(tester, const AsyncSlice<String>.idle(), 'async-idle');
    await expectSurface(
      tester,
      const AsyncSlice<String>.loading(),
      'async-loading',
    );
    await expectSurface(
      tester,
      const AsyncSlice<String>.ready(data: 'a', isRefreshing: false),
      'async-ready',
    );
    await expectSurface(
      tester,
      const AsyncSlice<String>.ready(data: 'a', isRefreshing: true),
      'async-refreshing',
    );
    await expectSurface(
      tester,
      AsyncSlice<String>.failed(failure: failure, staleData: 'old'),
      'async-failed',
    );
  });

  testWidgets('refreshing keeps the previous data visible', (tester) async {
    await tester.pumpWidget(
      host(const AsyncSlice<String>.ready(data: 'old', isRefreshing: true)),
    );

    expect(find.text('ready:old'), findsOneWidget);
  });

  testWidgets('a failure surfaces its stale data', (tester) async {
    await tester.pumpWidget(
      host(
        AsyncSlice<String>.failed(
          failure: AppFailure.network(message: 'boom'),
          staleData: 'old',
        ),
      ),
    );

    expect(find.text('failed:boom:old'), findsOneWidget);
  });
}
