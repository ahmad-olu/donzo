import 'package:donezo/storage/storage_migration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StorageMigrator', () {
    test('stores the current schema version on first run', () async {
      final store = _FakeStorageVersionStore();
      final migrator = StorageMigrator(store);

      await migrator.migrate();

      expect(store.version, 1);
      expect(store.writes, [1]);
    });

    test('runs pending migrations in version order', () async {
      final store = _FakeStorageVersionStore(version: 1);
      final applied = <int>[];
      final migrator = StorageMigrator(
        store,
        currentVersion: 3,
        migrations: [
          StorageMigration(
            version: 3,
            migrate: () async => applied.add(3),
          ),
          StorageMigration(
            version: 2,
            migrate: () async => applied.add(2),
          ),
        ],
      );

      await migrator.migrate();

      expect(applied, [2, 3]);
      expect(store.writes, [2, 3]);
      expect(store.version, 3);
    });

    test('rejects storage created by a newer app version', () async {
      final store = _FakeStorageVersionStore(version: 2);
      final migrator = StorageMigrator(store);

      await expectLater(
        migrator.migrate,
        throwsA(isA<UnsupportedError>()),
      );
      expect(store.writes, isEmpty);
    });
  });
}

class _FakeStorageVersionStore implements StorageVersionStore {
  _FakeStorageVersionStore({this.version = 0});

  int version;
  final writes = <int>[];

  @override
  Future<int> readSchemaVersion() async => version;

  @override
  Future<void> writeSchemaVersion(int version) async {
    this.version = version;
    writes.add(version);
  }
}
