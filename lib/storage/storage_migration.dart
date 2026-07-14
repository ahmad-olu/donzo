import 'package:hive_ce_flutter/hive_flutter.dart';

typedef StorageMigrationCallback = Future<void> Function();

class StorageMigration {
  const StorageMigration({
    required this.version,
    required this.migrate,
  });

  final int version;
  final StorageMigrationCallback migrate;
}

abstract interface class StorageVersionStore {
  Future<int> readSchemaVersion();

  Future<void> writeSchemaVersion(int version);
}

class HiveStorageVersionStore implements StorageVersionStore {
  HiveStorageVersionStore(this._box);

  static const boxName = 'storage_metadata';
  static const schemaVersionKey = 'schemaVersion';

  final Box<int> _box;

  static Future<HiveStorageVersionStore> open() async {
    final box = await Hive.openBox<int>(boxName);
    return HiveStorageVersionStore(box);
  }

  @override
  Future<int> readSchemaVersion() async {
    return _box.get(schemaVersionKey, defaultValue: 0) ?? 0;
  }

  @override
  Future<void> writeSchemaVersion(int version) async {
    await _box.put(schemaVersionKey, version);
  }
}

class StorageMigrator {
  const StorageMigrator(
    this._store, {
    this.currentVersion = 1,
    this.migrations = const [],
  });

  final StorageVersionStore _store;
  final int currentVersion;
  final List<StorageMigration> migrations;

  Future<void> migrate() async {
    final storedVersion = await _store.readSchemaVersion();
    if (storedVersion > currentVersion) {
      throw UnsupportedError(
        'Storage schema version $storedVersion is newer than supported '
        'version $currentVersion.',
      );
    }

    var migratedVersion = storedVersion;
    final pendingMigrations = [...migrations]
      ..sort((a, b) => a.version.compareTo(b.version));
    for (final migration in pendingMigrations) {
      if (migration.version <= migratedVersion ||
          migration.version > currentVersion) {
        continue;
      }

      await migration.migrate();
      await _store.writeSchemaVersion(migration.version);
      migratedVersion = migration.version;
    }

    if (migratedVersion < currentVersion) {
      await _store.writeSchemaVersion(currentVersion);
    }
  }
}

Future<void> migrateStorage() async {
  final store = await HiveStorageVersionStore.open();
  await StorageMigrator(store).migrate();
}
