import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/database/seed_catalog.dart';

void main() {
  String seed() => File('assets/content/dictionary_v1.json').readAsStringSync();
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
  test('rechaza palabras con categoría o fuente inexistente', () {
    for (final key in ['category_id', 'source_id']) {
      final data = jsonDecode(seed()) as Map<String, dynamic>;
      data['words'][0][key] = 'missing';
      expect(
        () => SeedCatalog.fromJson(jsonEncode(data)),
        throwsFormatException,
      );
    }
  });
  test('rechaza fechas inválidas sin inventar un reemplazo', () {
    final data = jsonDecode(seed()) as Map<String, dynamic>;
    data['words'][0]['create_at'] = 'invalid';
    expect(() => SeedCatalog.fromJson(jsonEncode(data)), throwsFormatException);
  });
}
