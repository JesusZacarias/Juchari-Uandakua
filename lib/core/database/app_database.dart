import 'package:sqflite/sqflite.dart';
import 'package:flutter/services.dart';
import 'package:juchari_uandakua/core/database/schema.dart';
import 'package:juchari_uandakua/core/database/seed_catalog.dart';
import 'package:juchari_uandakua/core/database/seed_importer.dart';
import 'package:path/path.dart';

const _databaseName = 'juchari_uandakua.db';

Future<Database> initDatabase({String? databasePath, String? seedJson}) async {
  final path = databasePath ?? join(await getDatabasesPath(), _databaseName);
  final catalog = SeedCatalog.fromJson(
    seedJson ?? await rootBundle.loadString('assets/content/catalog.json'),
  );

  final database = await openDatabase(
    path,
    version: databaseVersion,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, _) => createSchema(db),
    onUpgrade: _onUpgrade,
  );
  try {
    await importSeedCatalog(database, catalog);
    return database;
  } catch (_) {
    await database.close();
    rethrow;
  }
}

Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) await migrateV1ToV2(db);
  if (oldVersion < 3) await migrateV2ToV3(db);
}
