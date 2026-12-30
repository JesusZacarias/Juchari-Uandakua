import 'dart:convert';
import 'dart:typed_data';
import 'package:juchari_uandakua/core/database/seed_catalog.dart';
import 'package:juchari_uandakua/core/text/search_text.dart';
import 'audio_file.dart';
import 'csv.dart';

const audioFolder = 'assets/audio/';
const _maxAudioBytes = 2 * 1024 * 1024;
const _required = [
  'id', 'word_pur', 'word_es', 'category', 'phonetic', 'community', //
  'speaker_code', 'audio_file', 'source', 'source_page', 'review_status',
  'reviewer_code', 'permission_app',
];

class ImportResult {
  final Map<String, dynamic> catalog;

  /// Grabaciones que se copian a la app: ruta del recurso y contenido.
  final Map<String, Uint8List> audio;

  /// Grabaciones que el catálogo dejó de usar.
  final Set<String> unusedAudio;
  final List<String> added, updated, removed, skipped;
  final bool changed;
  const ImportResult({
    required this.catalog,
    required this.audio,
    required this.unusedAudio,
    required this.added,
    required this.updated,
    required this.removed,
    required this.skipped,
    required this.changed,
  });
}

/// Pasa la hoja de captura al catálogo sin escribir archivos.
///
/// Solo entran filas con permiso para la app, revisadas por alguien distinto de
/// quien habla. Contactos, notas y permisos nunca pasan al catálogo.
ImportResult importWords({
  required String catalogJson,
  required String csv,
  required Uint8List? Function(String fileName) readAudio,
  required DateTime now,
  bool includePending = false,
}) {
  final catalog = jsonDecode(catalogJson) as Map<String, dynamic>;
  List<Map<String, dynamic>> table(String key) =>
      (catalog[key] as List).cast<Map<String, dynamic>>();
  final words = table('words');
  final audioBefore = _audioOf(words);
  final retired = <String>{
    ...(catalog['retired_words'] as List? ?? const []).cast<String>(),
  };
  final rows = parseCsv(csv);
  if (rows.isEmpty) throw const FormatException('La hoja está vacía.');
  final header = rows.first;
  final missing = _required.where((name) => !header.contains(name));
  if (missing.isNotEmpty) {
    throw FormatException('Faltan columnas: ${missing.join(', ')}.');
  }

  final audio = <String, Uint8List>{};
  final added = <String>[], updated = <String>[];
  final removed = <String>[], skipped = <String>[];
  final seen = <String>{};

  for (var index = 1; index < rows.length; index++) {
    if (rows[index].every((cell) => cell.isEmpty)) continue;
    String cell(String name) {
      final column = header.indexOf(name);
      return column < rows[index].length ? rows[index][column] : '';
    }

    final meaning = cell('word_es');
    final speaker = cell('speaker_code').toLowerCase();
    final community = table('communities')
        .where(
          (item) =>
              item['id'] == cell('community') ||
              normalizeForSearch(item['name'] as String) ==
                  normalizeForSearch(cell('community')),
        )
        .toList();
    final id = cell('id').isNotEmpty
        ? cell('id')
        : _slug('${cell('community')}-$speaker-$meaning');
    final existing = words.where((word) => word['id'] == id).firstOrNull;

    // Lo que retira una palabra ya publicada.
    final withheld = <String>[
      if (!const ['si', 'sí'].contains(cell('permission_app').toLowerCase()))
        'sin permiso para la app',
    ];
    final status = cell('review_status').toLowerCase();
    final reviewer = cell('reviewer_code').toLowerCase();
    if (status == 'revisada') {
      if (reviewer.isEmpty || reviewer == speaker) {
        withheld.add('necesita revisión de otra persona (reviewer_code)');
      }
    } else if (status != 'pendiente') {
      withheld.add(
        status == 'en_duda' ? 'en duda' : 'review_status no reconocido',
      );
    } else if (!includePending) {
      withheld.add('revisión pendiente');
    }

    final repeated = !seen.add(id);

    // Lo que falta o está mal; no retira lo que ya estaba.
    final problems = <String>[
      if (cell('word_pur').isEmpty) 'falta word_pur',
      if (meaning.isEmpty) 'falta word_es',
      // Un nombre real aquí terminaría publicado.
      if (!RegExp(r'^[a-z]{1,3}\d{1,4}$').hasMatch(speaker))
        'speaker_code debe ser un código como H01',
      if (community.length != 1)
        'comunidad no registrada en el catálogo: "${cell('community')}"',
      if (!RegExp(r'^[a-z0-9][a-z0-9-]*$').hasMatch(id)) 'id inválido',
      if (repeated) 'fila repetida; si es otra forma, dale un id propio',
    ];
    final page = int.tryParse(cell('source_page'));
    if (cell('source_page').isNotEmpty && (page == null || page < 1)) {
      problems.add('source_page inválida');
    }
    final source = cell('source');
    final isPerson = source.isEmpty || source.toLowerCase() == speaker;
    if (!isPerson && !table('sources').any((item) => item['id'] == source)) {
      problems.add('fuente no registrada en el catálogo: "$source"');
    }
    var concept = table('concepts')
        .where(
          (item) =>
              (item['meaning_es'] as String).toLowerCase() ==
              meaning.toLowerCase(),
        )
        .firstOrNull;
    final category = table('categories')
        .where(
          (item) =>
              item['id'] == cell('category') ||
              normalizeForSearch(item['name_es'] as String) ==
                  normalizeForSearch(cell('category')),
        )
        .firstOrNull;
    if (concept == null && category == null) {
      problems.add('categoría no reconocida: "${cell('category')}"');
    }

    String? asset;
    Uint8List? sound;
    if (cell('audio_file').isNotEmpty && withheld.isEmpty) {
      final name = cell('audio_file');
      final extension = name.split('.').last.toLowerCase();
      final original = readAudio(name);
      if (original == null) {
        problems.add('no se encontró el audio $name');
      } else if (original.length > _maxAudioBytes) {
        problems.add('el audio pesa más de 2 MB; graba solo la palabra');
      } else {
        try {
          sound = cleanAudio(extension, original);
          asset = '$audioFolder$id.$extension';
        } on FormatException catch (error) {
          problems.add('$name: ${error.message}');
        }
      }
    }

    if (withheld.isNotEmpty || problems.isNotEmpty) {
      final reasons = [...withheld, ...problems].join('; ');
      skipped.add(
        'fila ${index + 1} (${meaning.isEmpty ? id : meaning}): $reasons',
      );
      if (withheld.isNotEmpty && existing != null && !repeated) {
        words.remove(existing);
        removed.add(id);
        retired.add(id);
      }
      continue;
    }

    if (concept == null) {
      concept = {
        'id': _freeId('concept-${_slug(meaning)}', table('concepts')),
        'meaning_es': meaning,
        'category_id': category!['id'],
        'note': null,
      };
      table('concepts').add(concept);
    }
    var sourceId = source;
    if (isPerson) {
      final place = community.single['name'] as String;
      sourceId = 'voz-${_slug(place)}-$speaker';
      if (!table('sources').any((item) => item['id'] == sourceId)) {
        table('sources').add({
          'id': sourceId,
          'type': 'person',
          'title': 'Voz de $place (${speaker.toUpperCase()})',
          'author': 'Persona colaboradora',
          'publisher': null,
          'edition': null,
          'url': null,
          'rights_status': 'app_permission',
        });
      }
    }
    final word = <String, dynamic>{
      'id': id,
      'concept_id': concept['id'],
      'community_id': community.single['id'],
      'word_pur': cell('word_pur'),
      'phonetic': cell('phonetic').isEmpty ? null : cell('phonetic'),
      'audio_asset': asset,
      'source_id': sourceId,
      'source_page': page,
      'review_status': status,
      'create_at': existing?['create_at'] ?? now.toUtc().toIso8601String(),
    };
    if (asset != null) audio[asset] = sound!;
    retired.remove(id);
    if (existing == null) {
      words.add(word);
      added.add(id);
    } else {
      if (jsonEncode(existing) != jsonEncode(word)) updated.add(id);
      words[words.indexOf(existing)] = word;
    }
  }

  // Significados y voces que se quedaron sin ninguna palabra.
  if (removed.isNotEmpty) {
    final concepts = {for (final word in words) word['concept_id']};
    final sources = {for (final word in words) word['source_id']};
    table('concepts').removeWhere((item) => !concepts.contains(item['id']));
    table('sources').removeWhere(
      (item) => item['type'] == 'person' && !sources.contains(item['id']),
    );
  }
  if (retired.isNotEmpty || catalog.containsKey('retired_words')) {
    catalog['retired_words'] = retired.toList()..sort();
  }
  final changed = jsonEncode(catalog) != jsonEncode(jsonDecode(catalogJson));
  if (changed) {
    catalog['content_version'] = (catalog['content_version'] as int) + 1;
  }
  // La misma validación que hará la app al abrir.
  SeedCatalog.fromJson(jsonEncode(catalog));
  return ImportResult(
    catalog: catalog,
    audio: audio,
    unusedAudio: audioBefore.difference(_audioOf(words)),
    added: added,
    updated: updated,
    removed: removed,
    skipped: skipped,
    changed: changed,
  );
}

Set<String> _audioOf(List<Map<String, dynamic>> words) => {
  for (final word in words) ?word['audio_asset'] as String?,
};

String _slug(String text) => normalizeForSearch(text)
    .replaceAll('ñ', 'n')
    .replaceAll(RegExp('[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// "papa" y "papá" son significados distintos aunque su id base sea igual.
String _freeId(String base, List<Map<String, dynamic>> rows) {
  final used = {for (final row in rows) row['id']};
  var id = base;
  for (var n = 2; used.contains(id); n++) {
    id = '$base-$n';
  }
  return id;
}
