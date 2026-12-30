import 'dart:convert';
import 'dart:typed_data';
import 'package:juchari_uandakua/core/database/seed_catalog.dart';
import 'package:juchari_uandakua/core/text/search_text.dart';
import 'audio_file.dart';
import 'csv.dart';

const audioFolder = 'assets/audio/';
const _maxAudioBytes = 2 * 1024 * 1024;
const _required = [
  'id', 'word_es', 'word_pur', 'origin', 'distinct_form', 'phonetic', //
  'community', 'speaker_code', 'audio_file', 'review_status', 'reviewer_code',
  'reviewer_community', 'confirm_source', 'confirm_page', 'permission_app',
  'category',
];

typedef _Row = Map<String, dynamic>;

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
/// Cada fila es el testimonio de una persona. Si su palabra ya existe con ese
/// significado, se suma a la misma forma; si no, crea una forma nueva. Contactos,
/// notas y permisos nunca pasan al catálogo.
ImportResult importWords({
  required String catalogJson,
  required String meaningsCsv,
  required String csv,
  required Uint8List? Function(String fileName) readAudio,
  required DateTime now,
  bool includePending = false,
}) {
  final catalog = jsonDecode(catalogJson) as _Row;
  List<_Row> table(String key) => (catalog[key] as List).cast<_Row>();
  final words = table('words');
  final testimonies = table('testimonies');
  final concepts = table('concepts');
  final categories = table('categories');
  final audioBefore = _audioOf(testimonies);
  final retired = <String>{
    ...(catalog['retired_words'] as List? ?? const []).cast<String>(),
  };
  final meanings = _sheet(meaningsCsv, ['id', 'tema', 'significado']);
  final rows = _sheet(csv, _required);

  final audio = <String, Uint8List>{};
  final added = <String>[], updated = <String>[];
  final removed = <String>[], skipped = <String>[];
  final seen = <String>{};

  for (final (line, cells) in rows) {
    String cell(String name) => cells[name] ?? '';
    final base = meanings.where((item) => _matches(item.$2, cell('word_es')));
    final meaning = base.length == 1
        ? _label(base.single.$2)
        : _spelling(cell('word_es'));
    final spelling = _spelling(cell('word_pur'));
    final speaker = cell('speaker_code').toLowerCase();
    final community = table(
      'communities',
    ).where((item) => _isCommunity(item, cell('community'))).toList();
    final id = cell('id').isNotEmpty
        ? cell('id')
        : _slug('${cell('community')}-$speaker-$meaning');
    final existing = _byId(testimonies, id);
    final repeated = !seen.add(id);

    // Lo que retira un testimonio ya publicado.
    final withheld = <String>[
      if (!_isYes(cell('permission_app'))) 'sin permiso para la app',
    ];
    final status = cell('review_status').toLowerCase();
    final book = cell('confirm_source');
    if (status == 'revisada') {
      final reviewer = cell('reviewer_code').toLowerCase();
      final byNeighbor =
          reviewer.isNotEmpty &&
          reviewer != speaker &&
          community.length == 1 &&
          _isCommunity(community.single, cell('reviewer_community'));
      if (!byNeighbor && book.isEmpty) {
        withheld.add(
          'la confirma otra persona de la misma comunidad (reviewer_code y '
          'reviewer_community) o un libro (confirm_source)',
        );
      }
    } else if (status != 'pendiente') {
      withheld.add(
        status == 'en_duda' ? 'en duda' : 'review_status no reconocido',
      );
    } else if (!includePending) {
      withheld.add('revisión pendiente');
    }

    // Lo que falta o está mal; no retira lo que ya estaba.
    final problems = <String>[
      if (spelling.isEmpty) 'falta word_pur',
      if (meaning.isEmpty) 'falta word_es',
      if (base.length > 1)
        'hay varios significados "$meaning"; escribe en word_es uno de estos: '
            '${base.map((item) => item.$2['id']).join(', ')}',
      // Un nombre real aquí terminaría publicado.
      if (!RegExp(r'^[a-z]{1,3}\d{1,4}$').hasMatch(speaker))
        'speaker_code debe ser un código como H01',
      if (community.length != 1)
        'comunidad no registrada en el catálogo: "${cell('community')}"',
      if (!RegExp(r'^[a-z0-9][a-z0-9-]*$').hasMatch(id)) 'id inválido',
      if (repeated) 'fila repetida; si es otra forma, dale un id propio',
    ];
    final page = int.tryParse(cell('confirm_page'));
    if (cell('confirm_page').isNotEmpty && (page == null || page < 1)) {
      problems.add('confirm_page inválida');
    }
    if (book.isNotEmpty &&
        !table(
          'sources',
        ).any((item) => item['id'] == book && item['type'] == 'book')) {
      problems.add('libro no registrado en el catálogo: "$book"');
    }
    final origin = cell('origin').toLowerCase();
    if (!const ['', 'purepecha', 'prestamo'].contains(origin)) {
      problems.add('origin debe ser purepecha, prestamo o quedar vacío');
    }
    final concept = concepts
        .where((item) => _same(item['meaning_es'] as String, meaning))
        .firstOrNull;
    final topic = base.length == 1 ? base.single.$2['tema']! : cell('category');
    var category = categories
        .where((item) => _same(item['name_es'] as String, topic))
        .firstOrNull;
    if (concept == null &&
        category == null &&
        !meanings.any((item) => item.$2['tema'] == topic)) {
      problems.add('categoría no reconocida: "$topic"');
    }

    // A qué forma pertenece este testimonio.
    final forms = words
        .where((word) => concept != null && word['concept_id'] == concept['id'])
        .toList();
    var form = forms
        .where((word) => _same(word['word_pur'] as String, spelling))
        .firstOrNull;
    final previous = existing == null
        ? null
        : _byId(words, existing['word_id'] as String);
    // Corregir la escritura del único testimonio conserva la palabra y con ella
    // los favoritos; si otros la respaldan, esta fila pasa a otra forma.
    final correction =
        form == null &&
        previous != null &&
        forms.contains(previous) &&
        testimonies.every(
          (item) =>
              item['word_id'] != previous['id'] ||
              item['id'] == id ||
              item['id'] == _bookId(id),
        );
    if (form == null && !_isYes(cell('distinct_form'))) {
      final similar = forms
          .where((word) => !(correction && word == previous))
          .where(
            (word) =>
                normalizeForSearch(word['word_pur'] as String) ==
                normalizeForSearch(spelling),
          )
          .firstOrNull;
      if (similar != null) {
        problems.add(
          'muy parecida a "${similar['word_pur']}"; si es la misma, escríbela '
          'igual; si es otra, pon si en distinct_form',
        );
      }
    }
    final target = form ?? (correction ? previous : null);
    if (origin.isNotEmpty &&
        !correction &&
        target?['origin'] != null &&
        target!['origin'] != origin) {
      problems.add('otra fila registró esta palabra como ${target['origin']}');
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
      skipped.add('fila $line (${meaning.isEmpty ? id : meaning}): $reasons');
      if (withheld.isNotEmpty && existing != null && !repeated) {
        testimonies.removeWhere(
          (item) => item['id'] == id || item['id'] == _bookId(id),
        );
        removed.add(id);
      }
      continue;
    }

    final before = jsonEncode([existing, _byId(testimonies, _bookId(id))]);
    final formBefore = jsonEncode(target);
    var conceptId = concept?['id'] as String?;
    if (conceptId == null) {
      if (category == null) {
        category = {
          'id': 'tema-${_slug(topic)}',
          'name_es': topic,
          'name_pur': '',
          'description': null,
        };
        categories.add(category);
      }
      conceptId = _freeId('concept-${_slug(meaning)}', concepts);
      concepts.add({
        'id': conceptId,
        'meaning_es': meaning,
        'category_id': category['id'],
        'note': null,
      });
    }
    if (target == null) {
      form = {
        'id': _freeId('${_slug(meaning)}-${_slug(spelling)}', words, retired),
        'concept_id': conceptId,
        'word_pur': spelling,
        'phonetic': null,
        'origin': null,
        'create_at': now.toUtc().toIso8601String(),
      };
      words.add(form);
    } else {
      form = target;
      if (correction) form['word_pur'] = spelling;
    }
    if (origin.isNotEmpty) form['origin'] = origin;
    if (cell('phonetic').isNotEmpty) form['phonetic'] = cell('phonetic');

    final place = community.single['name'] as String;
    final sourceId = 'voz-${_slug(place)}-$speaker';
    if (_byId(table('sources'), sourceId) == null) {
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
    _put(testimonies, {
      'id': id,
      'word_id': form['id'],
      'community_id': community.single['id'],
      'audio_asset': asset,
      'source_id': sourceId,
      'source_page': null,
      'review_status': status,
    });
    if (book.isEmpty) {
      testimonies.removeWhere((item) => item['id'] == _bookId(id));
    } else {
      _put(testimonies, {
        'id': _bookId(id),
        'word_id': form['id'],
        'community_id': null,
        'audio_asset': null,
        'source_id': book,
        'source_page': page,
        'review_status': 'revisada',
      });
    }
    if (asset != null) audio[asset] = sound!;
    if (existing == null) {
      added.add(id);
    } else if (before !=
            jsonEncode([
              _byId(testimonies, id),
              _byId(testimonies, _bookId(id)),
            ]) ||
        formBefore != jsonEncode(form)) {
      updated.add(id);
    }
  }

  // Formas sin ningún testimonio: se quitan también de los teléfonos.
  final supported = {for (final item in testimonies) item['word_id']};
  final orphans = {
    for (final word in words)
      if (!supported.contains(word['id'])) word['id'] as String,
  };
  if (orphans.isNotEmpty) {
    words.removeWhere((word) => orphans.contains(word['id']));
    retired.addAll(orphans);
    final used = {for (final word in words) word['concept_id']};
    concepts.removeWhere((item) => !used.contains(item['id']));
    final topics = {for (final item in concepts) item['category_id']};
    categories.removeWhere((item) => !topics.contains(item['id']));
  }
  final cited = {for (final item in testimonies) item['source_id']};
  table('sources').removeWhere(
    (item) => item['type'] == 'person' && !cited.contains(item['id']),
  );
  if (retired.isNotEmpty) catalog['retired_words'] = retired.toList()..sort();

  final changed = jsonEncode(catalog) != jsonEncode(jsonDecode(catalogJson));
  if (changed) {
    catalog['content_version'] = (catalog['content_version'] as int) + 1;
  }
  // La misma validación que hará la app al abrir.
  SeedCatalog.fromJson(jsonEncode(catalog));
  return ImportResult(
    catalog: catalog,
    audio: audio,
    unusedAudio: audioBefore.difference(_audioOf(testimonies)),
    added: added,
    updated: updated,
    removed: removed,
    skipped: skipped,
    changed: changed,
  );
}

/// Filas con su número de línea en la hoja y sus celdas por columna.
List<(int, Map<String, String>)> _sheet(String csv, List<String> required) {
  final rows = parseCsv(csv);
  if (rows.isEmpty) throw const FormatException('La hoja está vacía.');
  final header = rows.first;
  final missing = required.where((name) => !header.contains(name));
  if (missing.isNotEmpty) {
    throw FormatException('Faltan columnas: ${missing.join(', ')}.');
  }
  return [
    for (final (index, row) in rows.indexed)
      if (index > 0 && row.any((cell) => cell.isNotEmpty))
        (
          index + 1,
          {
            for (final (column, name) in header.indexed)
              name: column < row.length ? row[column] : '',
          },
        ),
  ];
}

bool _matches(Map<String, String> meaning, String text) =>
    text.isNotEmpty &&
    (meaning['id'] == text ||
        _same(meaning['significado']!, text) ||
        _same(_label(meaning), text));

/// "mañana (día siguiente)": la aclaración distingue significados iguales.
String _label(Map<String, String> meaning) {
  final note = meaning['aclaracion'] ?? '';
  final text = meaning['significado']!;
  return note.isEmpty ? text : '$text ($note)';
}

bool _isCommunity(_Row community, String text) =>
    community['id'] == text ||
    normalizeForSearch(community['name'] as String) == normalizeForSearch(text);

bool _isYes(String text) => const ['si', 'sí'].contains(text.toLowerCase());

/// Misma escritura, sin contar mayúsculas. Los acentos sí cuentan: pueden cambiar
/// el significado.
bool _same(String a, String b) =>
    _spelling(a).toLowerCase() == _spelling(b).toLowerCase();

const _composed = {
  'a\u0301': 'á', 'e\u0301': 'é', 'i\u0301': 'í', 'o\u0301': 'ó', //
  'u\u0301': 'ú', 'i\u0308': 'ï', 'u\u0308': 'ü', 'n\u0303': 'ñ',
  'A\u0301': 'Á', 'E\u0301': 'É', 'I\u0301': 'Í', 'O\u0301': 'Ó',
  'U\u0301': 'Ú', 'I\u0308': 'Ï', 'U\u0308': 'Ü', 'N\u0303': 'Ñ',
};

/// Unifica solo lo invisible: letras compuestas, tipo de apóstrofo y espacios.
String _spelling(String text) {
  var result = text;
  _composed.forEach((from, to) => result = result.replaceAll(from, to));
  return result
      .replaceAll(RegExp("['‘ʼ´`]"), '’')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _bookId(String testimonyId) => '$testimonyId-libro';

_Row? _byId(List<_Row> rows, String id) =>
    rows.where((row) => row['id'] == id).firstOrNull;

void _put(List<_Row> rows, _Row row) {
  final index = rows.indexWhere((item) => item['id'] == row['id']);
  if (index < 0) {
    rows.add(row);
  } else {
    rows[index] = row;
  }
}

Set<String> _audioOf(List<_Row> testimonies) => {
  for (final item in testimonies) ?item['audio_asset'] as String?,
};

String _slug(String text) => normalizeForSearch(text)
    .replaceAll('ñ', 'n')
    .replaceAll(RegExp('[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// Dos escrituras distintas pueden tener el mismo id base. Tampoco se reutiliza
/// el de una palabra retirada: la app volvería a borrarla.
String _freeId(String base, List<_Row> rows, [Set<String> retired = const {}]) {
  final used = {for (final row in rows) row['id'], ...retired};
  var id = base;
  for (var n = 2; used.contains(id); n++) {
    id = '$base-$n';
  }
  return id;
}
