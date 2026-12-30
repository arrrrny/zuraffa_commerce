import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce_example/app.dart';

/// The issue replaces the hardcoded storage stubs with the real sqlite durable
/// storage. These tests fail on the pre-change code (default boot was
/// `InMemoryPersistenceDescriptor`) and pass now.
///
/// Type-agnostic on purpose: the example's default boot composes the core
/// bootstrap's sqlite storage (a `SqliteDurableStorage` from `zuraffa_core`,
/// not the example's generated class), so identity is asserted behaviorally —
/// the in-memory stubs must be gone and a real sqlite database file must be
/// written — plus a behavioral append/read proof.
void main() {
  /// Removes the default sqlite file and its sidecars, so the default-boot
  /// assertions start from a fresh store and the tree stays clean.
  Future<void> removeDefaultDatabase() async {
    for (final suffix in <String>['', '-wal', '-shm']) {
      final file = File('zuraffa_durable.db$suffix');
      if (file.existsSync()) await file.delete();
    }
  }

  test('the default boot composes real sqlite storage, not the in-memory stubs', () async {
    // The default path is the CWD-relative `zuraffa_durable.db` — the app's
    // real default data file. Run this default-path assertion in a temp CWD so
    // the cleanup can only ever delete test-owned state and never a
    // developer's real database.
    final tempDir = await Directory.systemTemp.createTemp(
      'zuraffa_durable_test_',
    );
    final previousCwd = Directory.current;
    Directory.current = tempDir;
    addTearDown(() => Directory.current = previousCwd);
    addTearDown(() async {
      await removeDefaultDatabase();
      if (tempDir.existsSync()) await tempDir.delete(recursive: true);
    });

    final booted = await ZuraffaCommerceExampleApp.boot();
    expect(booted.errorOrNull, isNull, reason: '${booted.errorOrNull}');
    final app = booted.valueOrNull!;
    addTearDown(removeDefaultDatabase);
    addTearDown(app.dispose);

    // None of the four runtime storages is the in-memory stub.
    expect(app.journalStorage, isNot(isA<InMemoryJournalStorage>()));
    expect(app.outboxStorage, isNot(isA<InMemoryOutboxStorage>()));
    expect(app.taskStorage, isNot(isA<InMemoryTaskStorage>()));
    expect(app.idempotencyStorage, isNot(isA<InMemoryIdempotencyStorage>()));

    // A real sqlite database file was created at the default path — proof the
    // storage is genuinely sqlite-backed, not an in-memory stand-in.
    expect(File('zuraffa_durable.db').existsSync(), isTrue);

    // The real WAL journal is live over that storage.
    expect(app.walJournal, isNotNull);
  });

  test(
    'bootWith injects an sqlite connection and wires the real journal',
    () async {
      final path =
          '/tmp/issue131-override-${DateTime.now().microsecondsSinceEpoch}.db';
      final connection = sqlite3.openInMemory();
      addTearDown(connection.close);
      final booted = await ZuraffaCommerceExampleApp.bootWith(
        sqliteDatabase: connection,
        sqliteDatabasePath: path,
      );
      expect(booted.errorOrNull, isNull, reason: '${booted.errorOrNull}');
      final app = booted.valueOrNull!;
      addTearDown(app.dispose);

      expect(app.journalStorage, isNot(isA<InMemoryJournalStorage>()));
      // Enqueue through the real journal: the record is pending and visible.
      final record = await app.walJournal.appendWire(
        intentName: 'override_probe',
        wirePayload: <String, Object?>{'probe': true},
        replaySafe: true,
      );
      expect(await app.walJournal.readUncommitted(), contains(record));
    },
  );
}
