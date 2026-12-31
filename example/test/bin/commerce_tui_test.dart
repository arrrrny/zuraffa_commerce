// commerce_tui_test — the interactive zuraffa_tui admin dashboard (#105 Part B).
//
// Drives the real dashboard headless (a virtual terminal, no TTY) and checks
// interactive rendering (real orders + live WAL/outbox depths, no hardcoded
// zeros), keyboard navigation, live flag toggling through the FeatureFlagService,
// live queue depths after a write, and the --cli exit codes. The symbols come
// from the rewritten example/bin/commerce_tui.dart.
import 'package:nocterm_plus/nocterm.dart';
import 'package:test/test.dart';

import '../../bin/commerce_tui.dart'
    show CommerceTuiSession, buildDashboardApp, composeCommerceTui, runCli;

import 'package:zuraffa_core/zuraffa_core.dart';

// ---------------------------------------------------------------------------
// Headless virtual-terminal harness (adapted from zuraffa_tui's TuiHarness).
// ---------------------------------------------------------------------------

class _FakeClock {
  Duration _elapsed = Duration.zero;
  Duration get elapsed => _elapsed;
  void advance(Duration d) {
    if (d.isNegative) throw ArgumentError.value(d, 'duration');
    _elapsed += d;
  }
}

class _HarnessBinding extends NoctermTestBinding {
  // ignore: use_super_parameters — `_size` is mutated for resize.
  _HarnessBinding({required Size size, required this.clock})
    : _size = size,
      super(size: size);

  final _FakeClock clock;
  Size _size;

  @override
  Size get size => _size;

  void resize(Size s) => _size = s;

  @override
  void handleBeginFrame(Duration raw) => super.handleBeginFrame(clock.elapsed);
}

class TuiHarness {
  TuiHarness({Size size = const Size(100, 30)}) {
    _clock = _FakeClock();
    _binding = _HarnessBinding(size: size, clock: _clock);
  }

  late final _FakeClock _clock;
  late final _HarnessBinding _binding;
  final List<String> _frames = <String>[];

  Size get size => _binding.size;
  int get frameCount => _binding.frameCount;
  List<String> get frames => List<String>.unmodifiable(_frames);

  String get lastFrameText {
    final buffer = _requireBuffer();
    final lines = <String>[];
    for (var y = 0; y < buffer.height; y++) {
      final line = StringBuffer();
      for (var x = 0; x < buffer.width; x++) {
        final cell = buffer.getCell(x, y);
        line.write(cell.char == '\u200B' ? ' ' : cell.char);
      }
      lines.add(line.toString().trimRight());
    }
    while (lines.isNotEmpty && lines.last.isEmpty) {
      lines.removeLast();
    }
    return lines.join('\n');
  }

  Buffer _requireBuffer() {
    final buffer = _binding.lastBuffer;
    if (buffer == null) {
      throw StateError('No frame rendered yet; call mount()/pump() first.');
    }
    return buffer;
  }

  Future<void> mount(Component component) async {
    _binding.attachRootComponent(component);
    await pump();
  }

  Future<void> pump([Duration? duration]) async {
    if (duration != null) _clock.advance(duration);
    await _binding.pump();
    _frames.add(lastFrameText);
  }

  /// Shuts the binding down, resetting the nocterm singleton so the next
  /// test can mount a fresh harness (mirrors zuraffa_tui's TuiHarness.dispose).
  void shutdown() => _binding.shutdown();

  Future<void> pumpAndSettle({
    Duration step = const Duration(milliseconds: 100),
    int maxIterations = 30,
  }) async {
    await pump();
    var i = 0;
    while (_binding.hasScheduledFrame) {
      if (i++ >= maxIterations) {
        throw StateError('pumpAndSettle exceeded $maxIterations frames');
      }
      await pump(step);
    }
  }

  Future<void> type(String text) async {
    for (final rune in text.runes) {
      final c = String.fromCharCode(rune);
      _binding.sendKeyboardEvent(
        KeyboardEvent(
          logicalKey:
              LogicalKey.fromCharacter(c) ?? LogicalKey(rune, 'char($c)'),
          character: c,
        ),
      );
      await pump();
    }
  }

  Future<void> press(String key) async {
    final LogicalKey resolved;
    final String? character;
    switch (key) {
      case 'up':
        resolved = LogicalKey.arrowUp;
        character = null;
      case 'down':
        resolved = LogicalKey.arrowDown;
        character = null;
      case 'escape':
        resolved = LogicalKey.escape;
        character = null;
      case 'enter':
        resolved = LogicalKey.enter;
        character = null;
      default:
        resolved = LogicalKey.fromCharacter(key)!;
        character = key;
    }
    _binding.sendKeyboardEvent(
      KeyboardEvent(logicalKey: resolved, character: character),
    );
    await pump();
  }
}

void main() {
  group('commerce_tui dashboard (#105 Part B)', () {
    late CommerceTuiSession session;

    setUp(() async {
      session = await composeCommerceTui(
        persistence: const ZfaPersistenceDescriptor.inMemory(),
        seed: true,
      );
      addTearDown(session.dispose);
    });

    test(
      'renders real orders and live WAL/outbox depths, not hardcoded zeros',
      () async {
        await session.seedOutboxEntry();

        final harness = TuiHarness();
        addTearDown(harness.shutdown);
        await harness.mount(buildDashboardApp(session));
        await harness.pumpAndSettle();

        final frame = harness.lastFrameText;
        expect(frame, contains('ORDERS'), reason: 'orders panel');
        expect(frame, contains('QUEUES'), reason: 'queues panel');
        expect(frame, contains('FLAGS'), reason: 'flags panel');
        expect(frame, contains('o-seed-1'), reason: 'seeded order rendered');

        // Depths are read live from the real storages, never hardcoded.
        final outbox = session.outboxDepth();
        expect(outbox, greaterThan(0), reason: 'seeded outbox depth');
        expect(frame, contains('outbox=$outbox'), reason: 'live outbox depth');
        expect(
          frame,
          contains('wal=${session.walDepth()}'),
          reason: 'live wal depth',
        );
      },
    );

    test('keyboard navigation moves the order selection', () async {
      final harness = TuiHarness();
      addTearDown(harness.shutdown);
      await harness.mount(buildDashboardApp(session));
      await harness.pumpAndSettle();

      final before = harness.lastFrameText;
      await harness.press('j');
      await harness.pumpAndSettle();
      expect(
        harness.lastFrameText,
        isNot(before),
        reason: 'j moves the selection',
      );
      await harness.press('k');
      await harness.pumpAndSettle();
      expect(harness.lastFrameText, isNotNull);
    });

    test('f toggles a flag through the live FeatureFlagService', () async {
      final harness = TuiHarness();
      addTearDown(harness.shutdown);
      await harness.mount(buildDashboardApp(session));
      await harness.pumpAndSettle();

      const flag = 'checkout_v2';
      final before = session.flags.boolFlag(flag);
      await harness.press('f');
      await harness.pumpAndSettle();
      expect(
        session.flags.boolFlag(flag),
        isNot(before),
        reason: 'f toggles the flag live',
      );
      expect(harness.lastFrameText, contains('$flag=${!before}'));
    });

    test('a queue write is reflected after a refresh', () async {
      final harness = TuiHarness();
      addTearDown(harness.shutdown);
      await harness.mount(buildDashboardApp(session));
      await harness.pumpAndSettle();

      final before = session.outboxDepth();
      await session.seedOutboxEntry();
      await harness.press('r'); // refresh
      await harness.pumpAndSettle();

      expect(session.outboxDepth(), greaterThan(before));
      expect(
        harness.lastFrameText,
        contains('outbox=${session.outboxDepth()}'),
      );
    });

    test('--cli exit codes are real', () async {
      final out = StringBuffer();
      expect(await runCli(['queues'], session.commands, out), 0);
      expect(out.toString(), contains('outbox='));

      final out2 = StringBuffer();
      expect(
        await runCli(
          ['flags', 'toggle', 'checkout_v2'],
          session.commands,
          out2,
        ),
        0,
      );
      expect(out2.toString(), contains('checkout_v2='));

      final err = StringBuffer();
      expect(
        await runCli(['bogus'], session.commands, StringBuffer(), err: err),
        64,
        reason: 'usage error exits 64',
      );
    });
  });
}
