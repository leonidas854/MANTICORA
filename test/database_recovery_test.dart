import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:manticora/core/failure.dart';
import 'package:manticora/data/db/app_database.dart';
import 'package:manticora/data/repositories/storage_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.path);
  final String path;
  @override
  Future<String> getApplicationDocumentsPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late String databasePath;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('manticora-db-recovery-');
    PathProviderPlatform.instance = _Paths(temp.path);
    await AppDatabase.instance.resetForTesting();
    StorageService.instance.resetForTesting();
    final db = await AppDatabase.instance.database;
    databasePath = db.path;
  });

  tearDown(() async {
    await AppDatabase.instance.resetForTesting();
    StorageService.instance.resetForTesting();
    await temp.delete(recursive: true);
  });

  test('version one migration preserves page paths and leaves original provenance unknown', () async {
    final db = await AppDatabase.instance.database;
    await db.insert('documents', {
      'id': 'doc',
      'title': 'Legacy',
      'created_at': 1,
      'updated_at': 1,
    });
    await db.insert('pages', {
      'id': 'page',
      'document_id': 'doc',
      'position': 0,
      'original_file': 'legacy.jpg',
      'processed_file': 'page.jpg',
      'thumb_file': 'thumb.jpg',
    });
    for (final column in [
      'working_file',
      'original_sha256',
      'source_width',
      'source_height',
    ]) {
      await db.execute('ALTER TABLE pages DROP COLUMN $column');
    }
    await db.setVersion(1);
    await AppDatabase.instance.close();
    final migrated = await AppDatabase.instance.database;
    expect(await migrated.getVersion(), 2);
    final page = (await migrated.query('pages')).single;
    expect(page['original_file'], 'legacy.jpg');
    expect(page['original_sha256'], isNull);
    expect(page['working_file'], isNull);
    expect(page['source_width'], 0);
  });

  test(
    'opening a newer database does not replace it with an empty library',
    () async {
      final db = await AppDatabase.instance.database;
      await db.execute('CREATE TABLE future_data (content TEXT)');
      await db.insert('future_data', {
        'content': 'Documento que debe sobrevivir',
      });
      await db.setVersion(999);
      await AppDatabase.instance.close();

      await expectLater(
        AppDatabase.instance.database,
        throwsA(isA<AppFailure>()),
      );

      final preserved = await databaseFactoryFfi.openDatabase(databasePath);
      try {
        expect(await preserved.getVersion(), 999);
        expect(
          (await preserved.query('future_data')).single['content'],
          'Documento que debe sobrevivir',
        );
        expect(await File('$databasePath.corrupta').exists(), isFalse);
      } finally {
        await preserved.close();
      }
    },
  );

  test(
    'corruption recovery retains older backups and the damaged source',
    () async {
      await AppDatabase.instance.close();
      final previous = File('$databasePath.corrupta');
      await previous.writeAsString('respaldo anterior');
      final damaged = List<int>.filled(1024, 65);
      await File(databasePath).writeAsBytes(damaged);

      final recovered = await AppDatabase.instance.database;
      expect(await recovered.query('documents'), isEmpty);
      expect(await previous.readAsString(), 'respaldo anterior');
      final backups = await Directory(databasePath).parent
          .list(recursive: true)
          .where(
            (entry) =>
                entry is File &&
                entry.path != databasePath &&
                entry.path != previous.path,
          )
          .toList();
      var found = false;
      for (final entry in backups) {
        final bytes = await File(entry.path).readAsBytes();
        if (bytes.length == 1024 && bytes.every((byte) => byte == 65)) {
          found = true;
        }
      }
      expect(
        found,
        isTrue,
        reason: 'The damaged database must remain recoverable',
      );
    },
  );
}
