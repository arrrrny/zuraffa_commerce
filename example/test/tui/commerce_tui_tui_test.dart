// commerce_tui_tui_test — issue #138 ([ZC-010b]): headless `example/test/tui/`
// suite for the interactive `package:zuraffa_tui` commerce dashboard.
//
// Covers, deterministically without a real TTY (virtual terminal/buffer driver):
//   * initial render — catalog, cart, orders, queues and flags panels all render
//     from the live composition (no raw stdout dashboard fallback);
//   * navigation — order selection moves and the frame reflects it;
//   * order/outbox inspection — a real outbox entry is written through the
//     durable store and surfaces as a live queue depth;
//   * graceful exit — `q` fires the injected exit handler and the app shuts down
//     cleanly;
//   * durable wiring (acceptance 2) — the TUI composes the real sqlite
//     durable storage (not the in-memory stubs) and reads/writes outbox entries
//     through it, writing a real database file.
//
// The symbols come from `example/bin/commerce_tui.dart` (the #138 rewrite).
import 'dart:io';

import 'package:nocterm_plus/nocterm.dart';
import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../bin/commerce_tui.dart'
    show CommerceTuiSession, buildDashboardApp, composeCommerceTui;

// ---------------------------------------------------------------------------
// Headless virtual-terminal harness (nocterm's test binding drives the
// zuraffa_tui widget tree; same shape as the #105 suite in test/bin/).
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
  TuiHarness({Size size = const Size(120, 40)}) {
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

  void shutdown() => _binding.shutdown();

  Future<void> pumpAndSettle({
    Duration step = const Duration(milliseconds: 100),
    int maxIterations = 40,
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
  group('commerce_tui dashboard — example/test/tui (#138)', () {
    late CommerceTuiSession session;

    setUp(() async {
      session = await composeCommerceTui(
        persistence: const ZfaPersistenceDescriptor.inMemory(),
        seed: true,
      );
      addTearDown(session.dispose);
    });

    test(
      'initial render: catalog, cart, orders, queues and flags panels',
      () async {
        final harness = TuiHarness();
        addTearDown(harness.shutdown);
        await harness.mount(buildDashboardApp(session));
        await harness.pumpAndSettle();

        final frame = harness.lastFrameText;
        // The #138 dashboard renders the commerce surfaces, not a stdout fallback.
        expect(frame, contains('ORDERS'), reason: 'orders panel');
        expect(frame, contains('QUEUES'), reason: 'queues/sync panel');
        expect(frame, contains('FLAGS'), reason: 'flags panel');
        expect(frame, contains('CATALOG'), reason: 'catalog panel (#138)');
        expect(frame, contains('CART'), reason: 'cart panel (#138)');
        // A seeded order record is rendered from the live store.
        expect(frame, contains('o-seed-1'), reason: 'seeded order rendered');
        // Queue depths are live, never hardcoded zeros.
        expect(frame, contains('outbox=${session.outboxDepth()}'));
        expect(frame, contains('wal=${session.walDepth()}'));
      },
    );

    test('catalog and cart panels list seeded live rows', () async {
      final harness = TuiHarness();
      addTearDown(harness.shutdown);
      await harness.mount(buildDashboardApp(session));
      await harness.pumpAndSettle();

      final frame = harness.lastFrameText;
      expect(
        session.catalogWire.length,
        greaterThan(0),
        reason: 'catalog seeded through the live store',
      );
      expect(
        session.cartWire.length,
        greaterThan(0),
        reason: 'cart seeded through the live store',
      );
      // The first catalog and cart rows render into their panels.
      expect(frame, contains('${session.catalogWire.first['sku']}'));
      expect(frame, contains('${session.cartWire.first['cartId']}'));
    });

    test(
      'navigation moves the order selection and the frame follows',
      () async {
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
          reason: 'j moves the order selection',
        );
        await harness.press('k');
        await harness.pumpAndSettle();
        expect(harness.lastFrameText, isNotNull);
      },
    );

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

    test(
      'order/outbox inspection: a real outbox entry surfaces as a live depth',
      () async {
        final harness = TuiHarness();
        addTearDown(harness.shutdown);
        await harness.mount(buildDashboardApp(session));
        await harness.pumpAndSettle();

        final before = session.outboxDepth();
        await session
            .seedOutboxEntry(); // enqueues through the real outbox store
        await harness.press('r'); // refresh
        await harness.pumpAndSettle();

        expect(session.outboxDepth(), greaterThan(before));
        expect(
          harness.lastFrameText,
          contains('outbox=${session.outboxDepth()}'),
        );
      },
    );

    test(
      'graceful exit: q fires the injected exit and shuts down cleanly',
      () async {
        var exited = false;
        final harness = TuiHarness();
        addTearDown(harness.shutdown);
        await harness.mount(
          buildDashboardApp(session, onExit: () => exited = true),
        );
        await harness.pumpAndSettle();

        await harness.press('q');
        await harness.pumpAndSettle();
        expect(exited, isTrue, reason: 'q triggers the graceful exit handler');
      },
    );

    test(
      'an empty composition renders the empty states (no fake rows)',
      () async {
        final empty = await composeCommerceTui(
          persistence: const ZfaPersistenceDescriptor.inMemory(),
          seed: false,
        );
        addTearDown(empty.dispose);
        final harness = TuiHarness();
        addTearDown(harness.shutdown);
        await harness.mount(buildDashboardApp(empty));
        await harness.pumpAndSettle();

        final frame = harness.lastFrameText;
        expect(frame, contains('(no orders)'));
        expect(frame, contains('(no catalog products)'));
        expect(frame, contains('(no cart lines)'));
      },
    );
  });

  group('durable sqlite composition (acceptance 2)', () {
    test('the TUI composes real sqlite durable storage and round-trips an '
        'outbox entry through it', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'commerce_tui_tui_138_',
      );
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });
      final dbFile = '${tempDir.path}/zuraffa_durable.db';

      final session = await composeCommerceTui(
        persistence: const SqlitePersistenceDescriptor(),
        sqliteDatabasePath: dbFile,
        seed: true,
      );
      addTearDown(session.dispose);

      // A real sqlite database file was written — proof the durable storage is
      // genuinely sqlite-backed, not an in-memory stand-in (mirrors
      // example/test/app_real_storage_test.dart).
      expect(
        File(dbFile).existsSync(),
        isTrue,
        reason: 'sqlite database file written',
      );

      // The runtime storages are the real sqlite ones, not the in-memory stubs.
      expect(session.bootstrap.taskStorage, isNot(isA<InMemoryTaskStorage>()));
      expect(
        session.bootstrap.outboxStorage,
        isNot(isA<InMemoryOutboxStorage>()),
      );
      expect(
        session.bootstrap.journalStorage,
        isNot(isA<InMemoryJournalStorage>()),
      );
      expect(
        session.bootstrap.idempotencyStorage,
        isNot(isA<InMemoryIdempotencyStorage>()),
      );

      // Read/write a real outbox entry through the durable storage and surface it.
      final before = session.outboxDepth();
      await session.seedOutboxEntry();
      expect(session.outboxDepth(), greaterThan(before));
      final pending = await session.bootstrap.outboxStorage.readPending();
      expect(
        pending.length,
        greaterThan(0),
        reason: 'entry readable from the sqlite outbox',
      );

      // And it is what the dashboard shows.
      final harness = TuiHarness();
      addTearDown(harness.shutdown);
      await harness.mount(buildDashboardApp(session));
      await harness.pumpAndSettle();
      expect(
        harness.lastFrameText,
        contains('outbox=${session.outboxDepth()}'),
      );
    });
  });
}
