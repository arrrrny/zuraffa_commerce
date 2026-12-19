import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

/// Maps the five async surfaces to widgets (US2.3).
///
/// The five are: idle, loading, ready, refreshing (ready with a refresh in
/// flight) and failed (with optional stale data). Each surface is wrapped in a
/// keyed subtree so a test can assert exactly which one is showing.
class AsyncSliceView<T> extends StatelessWidget {
  const AsyncSliceView({
    super.key,
    required this.slice,
    required this.onReady,
    this.onIdle,
    this.onLoading,
    this.onFailed,
  });

  final AsyncSlice<T> slice;
  final Widget Function(T data) onReady;
  final Widget? onIdle;
  final Widget? onLoading;
  final Widget Function(AppFailure failure, T? stale)? onFailed;

  @override
  Widget build(BuildContext context) {
    final (String key, Widget child) = switch (slice) {
      AsyncSliceIdle<T>() => ('async-idle', onIdle ?? const SizedBox.shrink()),
      AsyncSliceLoading<T>() => (
        'async-loading',
        onLoading ?? const Center(child: CircularProgressIndicator()),
      ),
      AsyncSliceReady<T>(:final data, :final isRefreshing) =>
        isRefreshing
            ? ('async-refreshing', onReady(data))
            : ('async-ready', onReady(data)),
      AsyncSliceFailed<T>(:final failure, :final staleData) => (
        'async-failed',
        onFailed?.call(failure, staleData) ?? Text(failure.message),
      ),
    };
    return KeyedSubtree(key: ValueKey<String>(key), child: child);
  }
}
