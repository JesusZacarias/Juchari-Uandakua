import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/database/app_database.dart';
import 'package:juchari_uandakua/core/database/seed_catalog.dart';
import 'package:juchari_uandakua/core/database/seed_importer.dart';
import 'package:juchari_uandakua/features/dictionary/data/data_sources/dictionary_local_data_source_impl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late Database database;
  late String path;
  final seed = File('assets/content/catalog.json').readAsStringSync();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('juchari_db_test_');
    path = '${directory.path}/test.db';
    database = await initDatabase(databasePath: path, seedJson: seed);
  });
  tearDown(() async {
    if (database.isOpen) await database.close();
    await directory.delete(recursive: true);
  });

  test(
    'consulta ambos idiomas y devuelve null para un ID inexistente',
    () async {
      final source = DictionaryLocalDataSourceImpl(database);
      expect(await source.getAllWords(), hasLength(10));
      expect((await source.searchWords('ajo')).single.wordPur, 'ajusï');
      expect((await source.searchWords('ajusï')).single.wordEs, 'ajo');
      expect(await source.getWordById('missing'), isNull);
      expect((await source.getWordById('lathrop-2007-002'))!.wordEs, 'ajo');
    },
  );

  test('reabrir conserva favorito y evita duplicados del catálogo', () async {
    await database.insert('favorites', {
      'word_id': 'lathrop-2007-002',
      'created_at': '2026-10-19T00:00:00Z',
    });
    await database.close();
    database = await initDatabase(databasePath: path, seedJson: seed);
    expect(await database.query('words'), hasLength(10));
    expect(await database.query('categories'), hasLength(3));
    expect(
      (await database.query('favorites')).single['word_id'],
      'lathrop-2007-002',
    );
  });

  test(
    'actualizar contenido preserva la fecha de creación y el favorito',
    () async {
      await database.insert('favorites', {
        'word_id': 'lathrop-2007-002',
        'created_at': '2026-10-19T00:00:00Z',
      });
      final before = (await database.query(
        'words',
        where: 'id = ?',
        whereArgs: ['lathrop-2007-002'],
      )).single;
      final changed = jsonDecode(seed) as Map<String, dynamic>;
      changed['content_version'] = 3;
      changed['words'][1]['create_at'] = '2027-01-01T00:00:00Z';
      changed['categories'][0]['description'] = 'Nota editorial actualizada';
      await importSeedCatalog(
        database,
        SeedCatalog.fromJson(jsonEncode(changed)),
      );
      final after = (await database.query(
        'words',
        where: 'id = ?',
        whereArgs: ['lathrop-2007-002'],
      )).single;
      expect(after['create_at'], before['create_at']);
      expect(await database.query('favorites'), hasLength(1));
      expect(
        (await database.query(
          'categories',
          where: 'id = ?',
          whereArgs: ['seed-nature'],
        )).single['description'],
        'Nota editorial actualizada',
      );
    },
  );

  test('una palabra declarada retirada sale con su favorito', () async {
    for (final id in ['lathrop-2007-001', 'lathrop-2007-002']) {
      await database.insert('favorites', {
        'word_id': id,
        'created_at': '2026-10-19T00:00:00Z',
      });
    }
    final changed = jsonDecode(seed) as Map<String, dynamic>;
    (changed['words'] as List).removeAt(0);
    (changed['testimonies'] as List).removeAt(0);
    changed['retired_words'] = ['lathrop-2007-001'];
    await importSeedCatalog(
      database,
      SeedCatalog.fromJson(jsonEncode(changed)),
    );
    expect(await database.query('words'), hasLength(9));
    expect(
      (await database.query('favorites')).single['word_id'],
      'lathrop-2007-002',
    );
  });

  test(
    'SQLite rechaza un favorito que apunta a una palabra inexistente',
    () async {
      await expectLater(
        database.insert('favorites', {
          'word_id': 'missing',
          'created_at': '2026-10-19T00:00:00Z',
        }),
        throwsA(isA<DatabaseException>()),
      );
    },
  );

  test('un fallo intermedio revierte palabras y categorías del lote', () async {
    final before = await database.query('categories', orderBy: 'id');
    await database.execute("""
      CREATE TRIGGER reject_test_word BEFORE INSERT ON words
      WHEN NEW.word_pur = 'ajusï'
      BEGIN SELECT RAISE(ABORT, 'Fallo controlado para probar rollback'); END
    """);
    final changed = jsonDecode(seed) as Map<String, dynamic>;
    changed['categories'][0]['description'] = 'No debe persistir';
    for (final word in changed['words'] as List) {
      word['id'] = 'new-${word['id']}';
    }
    for (final item in changed['testimonies'] as List) {
      item['id'] = 'new-${item['id']}';
      item['word_id'] = 'new-${item['word_id']}';
    }
    await expectLater(
      importSeedCatalog(database, SeedCatalog.fromJson(jsonEncode(changed))),
      throwsA(isA<DatabaseException>()),
    );
    expect(await database.query('words'), hasLength(10));
    expect(await database.query('categories', orderBy: 'id'), before);
  });
}
