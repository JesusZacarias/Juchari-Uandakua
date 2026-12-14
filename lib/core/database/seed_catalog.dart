import 'dart:convert';

/// Valida el lote completo antes de permitir escrituras en SQLite.
class SeedCatalog {
  final int contentVersion;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> words;
  final List<Map<String, dynamic>> examples;

  SeedCatalog._(
    this.contentVersion,
    this.categories,
    this.words,
    this.examples,
  );

  factory SeedCatalog.fromJson(String text) {
    final data = jsonDecode(text) as Map<String, dynamic>;
    final version = data['content_version'];
    if (version is! int || version < 1) {
      throw const FormatException('Versión de contenido inválida.');
    }
    final sources = _rows(data, 'sources');
    final categories = _rows(data, 'categories');
    final words = _rows(data, 'words');
    final examples = _rows(data, 'examples');
    final sourceIds = _ids(sources);
    final categoryIds = _ids(categories);
    final wordIds = _ids(words);
    _ids(examples);
    for (final row in sources) {
      _text(row, 'title');
      _text(row, 'review_status');
    }
    for (final row in categories) {
      _text(row, 'name_es');
      // La tabla requiere texto, pero no inventamos una traducción desconocida.
      if (row['name_pur'] is! String) {
        throw const FormatException(
          'name_pur debe ser texto; puede estar vacío.',
        );
      }
      _optionalText(row, 'description');
    }
    for (final row in words) {
      _text(row, 'word_pur');
      _text(row, 'word_es');
      _text(row, 'create_at');
      DateTime.parse(row['create_at'] as String);
      _optionalText(row, 'phonetic');
      if (!categoryIds.contains(row['category_id']) ||
          !sourceIds.contains(row['source_id'])) {
        throw const FormatException('Palabra sin categoría o fuente válida.');
      }
      if (row['source_page'] != null &&
          (row['source_page'] is! int || (row['source_page'] as int) < 1)) {
        throw const FormatException('Página de fuente inválida.');
      }
    }
    for (final row in examples) {
      _text(row, 'example_pur');
      _text(row, 'example_es');
      if (!wordIds.contains(row['word_id'])) {
        throw const FormatException('Ejemplo sin palabra válida.');
      }
    }
    return SeedCatalog._(version, categories, words, examples);
  }

  static List<Map<String, dynamic>> _rows(
    Map<String, dynamic> data,
    String key,
  ) {
    final value = data[key];
    if (value is! List || value.any((row) => row is! Map<String, dynamic>)) {
      throw FormatException('Lista inválida: $key.');
    }
    return value.cast<Map<String, dynamic>>();
  }

  static Set<String> _ids(List<Map<String, dynamic>> rows) {
    final ids = <String>{};
    for (final row in rows) {
      final id = _text(row, 'id');
      if (!ids.add(id)) throw FormatException('ID duplicado: $id.');
    }
    return ids;
  }

  static String _text(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Texto obligatorio inválido: $key.');
    }
    return value;
  }

  static void _optionalText(Map<String, dynamic> row, String key) {
    if (row[key] != null && row[key] is! String) {
      throw FormatException('Texto opcional inválido: $key.');
    }
  }
}
