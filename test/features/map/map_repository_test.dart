import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/database/app_database.dart';
import 'package:juchari_uandakua/features/map/data/map_repository_impl.dart';
import 'package:juchari_uandakua/features/map/domain/get_voices_map_use_case.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => throw UnimplementedError();
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      File(key).readAsString();
}

void main() {
  late Directory directory;
  late Database db;
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('juchari_map_');
    db = await initDatabase(
      databasePath: '${directory.path}/map.db',
      seedJson: File('assets/content/catalog.json').readAsStringSync(),
    );
  });
  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  test(
    'Nurio está en el mapa, en su municipio y todavía sin palabras',
    () async {
      final repository = MapRepositoryImpl(db, FileBundle());
      final map = await GetVoicesMapUseCase(repository)();
      final nurio = map.communities.single;
      expect(nurio.name, 'Nurio');
      // Las palabras de Lathrop no indican comunidad: no se atribuyen a Nurio.
      expect(map.hasVoice(nurio), isFalse);
      final outline = map.outline;
      expect(nurio.longitude, inInclusiveRange(outline.west, outline.east));
      expect(nurio.latitude, inInclusiveRange(outline.south, outline.north));
      final home = outline.municipalities.singleWhere(
        (item) => item.id == nurio.municipalityId,
      );
      expect(home.name, nurio.municipality);
    },
  );

  test('compara solo las palabras del significado pedido', () async {
    await db.update(
      'words',
      {'community_id': '160650006'},
      where: 'id IN (?, ?)',
      whereArgs: ['lathrop-2007-002', 'lathrop-2007-006'],
    );
    final useCase = GetVoicesMapUseCase(MapRepositoryImpl(db, FileBundle()));
    final all = await useCase();
    expect(all.wordsOf(all.communities.single), hasLength(2));
    final one = await useCase(conceptId: 'concept-lathrop-2007-002');
    expect(one.meaning, 'ajo');
    final word = one.wordsOf(one.communities.single).single;
    expect(word.wordPur, 'ajusï');
    expect(word.communityName, 'Nurio');
  });
}
