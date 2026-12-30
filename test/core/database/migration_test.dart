import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/database/app_database.dart';
import 'package:juchari_uandakua/core/database/schema.dart';
import 'package:juchari_uandakua/features/dictionary/data/data_sources/dictionary_local_data_source_impl.dart';
import 'package:juchari_uandakua/features/favorites/data/sqlite_favorites_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Copia literal del esquema publicado en la versión 1.
const _v1 = [
  'CREATE TABLE categories (id TEXT PRIMARY KEY, name_es TEXT NOT NULL, '
      'name_pur TEXT NOT NULL, description TEXT)',
  'CREATE TABLE words (id TEXT PRIMARY KEY, word_pur TEXT NOT NULL, '
      'word_es TEXT NOT NULL, phonetic TEXT, category_id TEXT NOT NULL, '
      'create_at TEXT NOT NULL, '
      'FOREIGN KEY (category_id) REFERENCES categories(id))',
  'CREATE TABLE examples (id TEXT PRIMARY KEY, word_id TEXT NOT NULL, '
      'example_pur TEXT NOT NULL, example_es TEXT NOT NULL, '
      'FOREIGN KEY (word_id) REFERENCES words(id))',
  'CREATE TABLE favorites (word_id TEXT PRIMARY KEY, created_at TEXT NOT NULL, '
      'FOREIGN KEY (word_id) REFERENCES words(id))',
];

void main() {
  late Directory directory;
  late String path;
  final seed = File('assets/content/catalog.json').readAsStringSync();
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('juchari_v1_');
    path = '${directory.path}/v1.db';
    final old = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        for (final sql in _v1) {
          await db.execute(sql);
        }
      },
    );
    await old.insert('categories', {
      'id': 'seed-nature',
      'name_es': 'Naturaleza y alimentos',
      'name_pur': '',
    });
    for (final (id, pur, es) in [
      ('lathrop-2007-002', 'ajusï', 'ajo'),
      ('local-only', 'texto de prueba', 'entrada fuera del catálogo'),
    ]) {
      await old.insert('words', {
        'id': id,
        'word_pur': pur,
        'word_es': es,
        'category_id': 'seed-nature',
        'create_at': '2026-10-18T00:00:00.000Z',
      });
      await old.insert('favorites', {
        'word_id': id,
        'created_at': '2026-10-19T00:00:00.000Z',
      });
    }
    await old.insert('examples', {
      'id': 'example',
      'word_id': 'local-only',
      'example_pur': 'ejemplo sintético',
      'example_es': 'ejemplo sintético',
    });
    await old.close();
  });
  tearDown(() => directory.delete(recursive: true));

  test('migrar desde v1 conserva favoritos, palabras y ejemplos', () async {
    var db = await initDatabase(databasePath: path, seedJson: seed);
    expect(await db.getVersion(), 3);
    final favorites = await SqliteFavoritesRepository(db).getFavorites();
    expect(
      favorites.map((word) => (word.id, word.wordPur, word.wordEs)),
      unorderedEquals([
        ('lathrop-2007-002', 'ajusï', 'ajo'),
        ('local-only', 'texto de prueba', 'entrada fuera del catálogo'),
      ]),
    );
    final source = DictionaryLocalDataSourceImpl(db);
    expect(await source.getExamples('local-only'), hasLength(1));
    // Diez del catálogo y una local; ajo no se duplica.
    expect(await source.getAllWords(), hasLength(11));
    expect(await db.query('concepts'), hasLength(11));
    expect((await source.searchWords('ajusi')).single.wordEs, 'ajo');
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);

    // Abrir de nuevo no repite la migración ni pierde datos.
    await db.close();
    db = await initDatabase(databasePath: path, seedJson: seed);
    expect(await SqliteFavoritesRepository(db).getFavorites(), hasLength(2));
    await db.close();
  });

  test('migrar de v2 a v3 conserva favoritos y separa testimonios', () async {
    final v2 = '${directory.path}/v2.db';
    final old = await openDatabase(
      v2,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) => createSchemaV2(db),
    );
    await old.insert('communities', {
      'id': '160650006',
      'name': 'Nurio',
      'municipality': 'Paracho',
      'region': 'Meseta',
      'latitude': 19.6,
      'longitude': -102.1,
    });
    await old.insert('categories', {
      'id': 'seed-nature',
      'name_es': 'Naturaleza y alimentos',
      'name_pur': '',
    });
    await old.insert('concepts', {
      'id': 'local-concept',
      'meaning_es': 'prueba',
      'search_es': 'prueba',
      'category_id': 'seed-nature',
    });
    await old.insert('words', {
      'id': 'local-only',
      'concept_id': 'local-concept',
      'community_id': '160650006',
      'word_pur': 'texto de prueba',
      'search_pur': 'texto de prueba',
      'audio_asset': 'assets/audio/prueba.m4a',
      'review_status': 'revisada',
      'create_at': '2026-10-18T00:00:00.000Z',
    });
    await old.insert('favorites', {
      'word_id': 'local-only',
      'created_at': '2026-10-19T00:00:00.000Z',
    });
    await old.close();

    final db = await initDatabase(databasePath: v2, seedJson: seed);
    expect(await db.getVersion(), 3);
    final word = (await SqliteFavoritesRepository(db).getFavorites()).single;
    expect(word.id, 'local-only');
    final testimony = word.testimonies.single;
    expect(testimony.communityName, 'Nurio');
    expect(testimony.regionName, 'Sierra o Meseta');
    expect(testimony.isReviewed, isTrue);
    expect(word.voiceIn('sierra'), 'assets/audio/prueba.m4a');
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    await db.close();
  });
}
