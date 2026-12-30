import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/database/app_database.dart';
import 'package:juchari_uandakua/features/dictionary/presentation/widgets/word_places.dart';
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

  test('dos pueblos en la Sierra, en su municipio y sin palabras', () async {
    final map = await GetVoicesMapUseCase(
      MapRepositoryImpl(db, FileBundle()),
    )();
    expect(map.regions, hasLength(4));
    expect(map.initialRegion!.id, 'sierra');
    expect(map.communities.map((item) => item.name), [
      'Nurio',
      'Santa Cruz Tanaco',
    ]);
    // Las palabras de Lathrop no indican comunidad: no se atribuyen a nadie.
    expect(map.words, isEmpty);
    final outline = map.outline;
    for (final item in map.communities) {
      expect(item.regionId, 'sierra');
      expect(item.longitude, inInclusiveRange(outline.west, outline.east));
      expect(item.latitude, inInclusiveRange(outline.south, outline.north));
      final home = outline.municipalities.singleWhere(
        (municipality) => municipality.id == item.municipalityId,
      );
      expect(home.name, item.municipality);
    }
  });

  test(
    'una forma igual en dos pueblos es una palabra, dos testimonios',
    () async {
      for (final (id, community) in [('n', '160650006'), ('t', '160240004')]) {
        await db.insert('testimonies', {
          'id': id,
          'word_id': 'lathrop-2007-002',
          'community_id': community,
          'audio_asset': id == 't' ? 'assets/audio/t.m4a' : null,
          'review_status': 'pendiente',
        });
      }
      await db.insert('testimonies', {
        'id': 'otra',
        'word_id': 'lathrop-2007-006',
        'community_id': '160650006',
        'review_status': 'pendiente',
      });
      final useCase = GetVoicesMapUseCase(MapRepositoryImpl(db, FileBundle()));
      expect((await useCase()).words, hasLength(2));
      final one = await useCase(conceptId: 'concept-lathrop-2007-002');
      expect(one.meaning, 'ajo');
      final word = one.wordsOf(one.regions.first).single;
      expect(word.testimonies, hasLength(3));
      expect(
        wordPlaces(word),
        'Sierra o Meseta · Voz de Santa Cruz Tanaco; también en Nurio',
      );
      expect(one.wordsOf(one.regions.last), isEmpty);
    },
  );
}
