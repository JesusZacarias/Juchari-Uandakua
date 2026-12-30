import 'dart:convert';

/// Valida el lote completo antes de permitir escrituras en SQLite.
class SeedCatalog {
  final int contentVersion;
  final List<Map<String, dynamic>> regions;
  final List<Map<String, dynamic>> communities;
  final List<Map<String, dynamic>> sources;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> concepts;
  final List<Map<String, dynamic>> words;
  final List<Map<String, dynamic>> testimonies;
  final List<Map<String, dynamic>> examples;

  /// Palabras que se quitan de los teléfonos que ya las tenían, por ejemplo
  /// cuando alguien pide retirar su aportación.
  final Set<String> retiredWords;

  SeedCatalog._(
    this.contentVersion,
    this.regions,
    this.communities,
    this.sources,
    this.categories,
    this.concepts,
    this.words,
    this.testimonies,
    this.examples,
    this.retiredWords,
  );

  factory SeedCatalog.fromJson(String text) {
    final data = jsonDecode(text) as Map<String, dynamic>;
    final version = data['content_version'];
    if (version is! int || version < 1) {
      throw const FormatException('Versión de contenido inválida.');
    }
    final regions = _rows(data, 'regions');
    final communities = _rows(data, 'communities');
    final sources = _rows(data, 'sources');
    final categories = _rows(data, 'categories');
    final concepts = _rows(data, 'concepts');
    final words = _rows(data, 'words');
    final testimonies = _rows(data, 'testimonies');
    final examples = _rows(data, 'examples');
    final sourceIds = _ids(sources);
    final categoryIds = _ids(categories);
    final regionIds = _ids(regions);
    final communityIds = _ids(communities);
    final conceptIds = _ids(concepts);
    final wordIds = _ids(words);
    _ids(testimonies);
    _ids(examples);
    for (final row in regions) {
      _text(row, 'name');
    }
    for (final row in sources) {
      _text(row, 'type');
      _text(row, 'title');
      _text(row, 'rights_status');
      for (final key in ['author', 'publisher', 'edition', 'url']) {
        _optionalText(row, key);
      }
    }
    for (final row in communities) {
      _text(row, 'name');
      _text(row, 'municipality');
      if (!regionIds.contains(row['region_id'])) {
        throw const FormatException('Comunidad sin región válida.');
      }
      _coordinate(row, 'latitude', 90);
      _coordinate(row, 'longitude', 180);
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
    for (final row in concepts) {
      _text(row, 'meaning_es');
      _optionalText(row, 'note');
      if (!categoryIds.contains(row['category_id'])) {
        throw const FormatException('Significado sin categoría válida.');
      }
    }
    for (final row in words) {
      _text(row, 'word_pur');
      _text(row, 'create_at');
      DateTime.parse(row['create_at'] as String);
      _optionalText(row, 'phonetic');
      if (!const [null, 'purepecha', 'prestamo'].contains(row['origin'])) {
        throw const FormatException('Origen de palabra inválido.');
      }
      if (!conceptIds.contains(row['concept_id'])) {
        throw const FormatException('Palabra sin significado válido.');
      }
    }
    for (final row in testimonies) {
      _optionalText(row, 'audio_asset');
      final audio = row['audio_asset'] as String?;
      if (audio != null && !audio.startsWith('assets/audio/')) {
        throw const FormatException('Ruta de audio inválida.');
      }
      // Las entradas en duda no se empaquetan hasta resolverse.
      if (!const ['pendiente', 'revisada'].contains(row['review_status'])) {
        throw const FormatException('Estado de revisión inválido.');
      }
      if (row['community_id'] != null &&
          !communityIds.contains(row['community_id'])) {
        throw const FormatException('Testimonio con comunidad inexistente.');
      }
      if (!wordIds.contains(row['word_id']) ||
          !sourceIds.contains(row['source_id'])) {
        throw const FormatException('Testimonio sin palabra o fuente válida.');
      }
      if (row['source_page'] != null &&
          (row['source_page'] is! int || (row['source_page'] as int) < 1)) {
        throw const FormatException('Página de fuente inválida.');
      }
    }
    if (wordIds.difference({
      for (final row in testimonies) row['word_id'],
    }).isNotEmpty) {
      throw const FormatException('Hay una palabra sin testimonio.');
    }
    for (final row in examples) {
      _text(row, 'example_pur');
      _text(row, 'example_es');
      if (!wordIds.contains(row['word_id'])) {
        throw const FormatException('Ejemplo sin palabra válida.');
      }
    }
    final retired = data['retired_words'] ?? const <dynamic>[];
    if (retired is! List || retired.any((id) => id is! String)) {
      throw const FormatException('Lista inválida: retired_words.');
    }
    if (retired.any(wordIds.contains)) {
      throw const FormatException('Una palabra retirada sigue en el catálogo.');
    }
    return SeedCatalog._(
      version,
      regions,
      communities,
      sources,
      categories,
      concepts,
      words,
      testimonies,
      examples,
      retired.cast<String>().toSet(),
    );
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

  static void _coordinate(Map<String, dynamic> row, String key, num limit) {
    final value = row[key];
    if (value is! num || value.abs() > limit) {
      throw FormatException('Coordenada inválida: $key.');
    }
  }

  static void _optionalText(Map<String, dynamic> row, String key) {
    if (row[key] != null && row[key] is! String) {
      throw FormatException('Texto opcional inválido: $key.');
    }
  }
}
