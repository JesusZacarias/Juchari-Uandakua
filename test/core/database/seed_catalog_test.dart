import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/database/seed_catalog.dart';

void main() {
  String seed() => File('assets/content/catalog.json').readAsStringSync();
  test('el lote trae diez entradas documentadas y conserva ï', () {
    final catalog = SeedCatalog.fromJson(seed());
    expect(catalog.words, hasLength(10));
    expect(catalog.words.any((word) => word['word_pur'] == 'ajusï'), isTrue);
    expect(catalog.examples, isEmpty);
  });
  test('rechaza un ID duplicado antes de escribir', () {
    final data = jsonDecode(seed()) as Map<String, dynamic>;
    (data['words'] as List).add((data['words'] as List).first);
    expect(() => SeedCatalog.fromJson(jsonEncode(data)), throwsFormatException);
  });
  test('rechaza referencias inexistentes y palabras sin testimonio', () {
    for (final (table, key) in [
      ('words', 'concept_id'),
      ('testimonies', 'word_id'),
      ('testimonies', 'community_id'),
      ('testimonies', 'source_id'),
      ('communities', 'region_id'),
    ]) {
      final data = jsonDecode(seed()) as Map<String, dynamic>;
      data[table][0][key] = 'missing';
      expect(
        () => SeedCatalog.fromJson(jsonEncode(data)),
        throwsFormatException,
      );
    }
  });
  test('rechaza coordenadas y estados de revisión inválidos', () {
    final place = jsonDecode(seed()) as Map<String, dynamic>;
    place['communities'][0]['latitude'] = 190;
    expect(
      () => SeedCatalog.fromJson(jsonEncode(place)),
      throwsFormatException,
    );
    final doubtful = jsonDecode(seed()) as Map<String, dynamic>;
    doubtful['testimonies'][0]['review_status'] = 'en_duda';
    expect(
      () => SeedCatalog.fromJson(jsonEncode(doubtful)),
      throwsFormatException,
    );
  });
  test(
    'rechaza audio fuera de su carpeta y retirar lo que sigue publicado',
    () {
      final audio = jsonDecode(seed()) as Map<String, dynamic>;
      audio['testimonies'][0]['audio_asset'] = 'otra/voz.m4a';
      final retired = jsonDecode(seed()) as Map<String, dynamic>;
      retired['retired_words'] = ['lathrop-2007-001'];
      for (final data in [audio, retired]) {
        expect(
          () => SeedCatalog.fromJson(jsonEncode(data)),
          throwsFormatException,
        );
      }
    },
  );
  test('rechaza fechas inválidas sin inventar un reemplazo', () {
    final data = jsonDecode(seed()) as Map<String, dynamic>;
    data['words'][0]['create_at'] = 'invalid';
    expect(() => SeedCatalog.fromJson(jsonEncode(data)), throwsFormatException);
  });
}
