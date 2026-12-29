import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:juchari_uandakua/core/database/app_database.dart';
import 'package:juchari_uandakua/features/favorites/data/sqlite_favorites_repository.dart';
import 'package:juchari_uandakua/features/dictionary/data/data_sources/dictionary_local_data_source_impl.dart';
import 'package:juchari_uandakua/features/dictionary/data/respositories/dictionary_repository_impl.dart';

void main() {
  late Directory directory;
  late Database db;
  late String path;
  final seed = File('assets/content/catalog.json').readAsStringSync();
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('juchari_mvp_');
    path = '${directory.path}/catalog.db';
    db = await initDatabase(databasePath: path, seedJson: seed);
  });
  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });
  test(
    'favorito idempotente sobrevive a reabrir y se elimina realmente',
    () async {
      var repo = SqliteFavoritesRepository(db);
      await repo.setFavorite('lathrop-2007-002', true);
      await repo.setFavorite('lathrop-2007-002', true);
      await db.close();
      db = await initDatabase(databasePath: path, seedJson: seed);
      repo = SqliteFavoritesRepository(db);
      expect((await repo.getFavorites()).single.wordEs, 'ajo');
      await repo.setFavorite('lathrop-2007-002', false);
      expect(await repo.getFavorites(), isEmpty);
    },
  );
  test('no permite favoritos huérfanos', () async {
    await expectLater(
      SqliteFavoritesRepository(db).setFavorite('missing', true),
      throwsA(isA<DatabaseException>()),
    );
  });
  test('búsqueda literal, Unicode y filtro de categoría', () async {
    final repo = DictionaryRepositoryImpl(DictionaryLocalDataSourceImpl(db));
    expect((await repo.searchWords(' AJUSÏ ')).single.wordEs, 'ajo');
    expect(await repo.searchWords('%'), isEmpty);
    expect(await repo.searchWords('’'), isEmpty);
    expect((await repo.searchWords('ajusi')).single.wordPur, 'ajusï');
    expect((await repo.searchWords('ARBOL')).single.wordEs, 'árbol');
    expect(await repo.searchWords('ajo', categoryId: 'seed-daily'), isEmpty);
    expect(await repo.getCategories(), hasLength(3));
    expect(await repo.getExamples('lathrop-2007-002'), isEmpty);
  });
}
