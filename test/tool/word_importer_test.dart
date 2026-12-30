import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import '../../tool/src/audio_file.dart';
import '../../tool/src/csv.dart';
import '../../tool/src/word_importer.dart';

const header =
    'id,word_pur,word_es,category,phonetic,region,community,speaker_code,'
    'audio_file,source,source_page,review_status,reviewer_code,permission_app,notes';

/// Textos sintéticos: no representan datos lingüísticos.
String row({
  String pur = 'texto a',
  String es = 'prueba',
  String category = 'Vida cotidiana',
  String community = 'Nurio',
  String speaker = 'H01',
  String audio = '',
  String status = 'revisada',
  String reviewer = 'H02',
  String app = 'si',
}) =>
    ',$pur,$es,$category,,Meseta,$community,$speaker,$audio,$speaker,,'
    '$status,$reviewer,$app,nota privada';

List<int> box(String type, List<int> payload) => [
  ...(ByteData(4)..setUint32(0, payload.length + 8)).buffer.asUint8List(),
  ...ascii.encode(type),
  ...payload,
];

Uint8List m4a({String codec = 'mp4a', String title = ''}) =>
    Uint8List.fromList([
      ...box('ftyp', ascii.encode('M4A ')),
      ...box('moov', [
        ...box(
          'trak',
          box(
            'mdia',
            box(
              'minf',
              box(
                'stbl',
                box('stsd', [
                  0,
                  0,
                  0,
                  0,
                  0,
                  0,
                  0,
                  1,
                  ...box(codec, List.filled(8, 0)),
                ]),
              ),
            ),
          ),
        ),
        ...box('udta', utf8.encode(title)),
      ]),
      ...box('mdat', [1, 2, 3]),
    ]);

void main() {
  final seed = File('assets/content/catalog.json').readAsStringSync();
  ImportResult run(
    List<String> rows, {
    String? catalog,
    Map<String, Uint8List> files = const {},
    bool pending = false,
  }) => importWords(
    catalogJson: catalog ?? seed,
    csv: [header, ...rows].join('\n'),
    readAudio: (name) => files[name],
    now: DateTime.utc(2026, 12, 30),
    includePending: pending,
  );
  Map<String, dynamic> wordOf(ImportResult result, String id) =>
      (result.catalog['words'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((word) => word['id'] == id);

  test('agrega una palabra revisada, con su voz y sin datos privados', () {
    final result = run([row(audio: 'a.m4a')], files: {'a.m4a': m4a()});
    expect(result.added, ['nurio-h01-prueba']);
    final word = wordOf(result, 'nurio-h01-prueba');
    expect(word['community_id'], '160650006');
    expect(word['audio_asset'], 'assets/audio/nurio-h01-prueba.m4a');
    expect(result.audio.keys, [word['audio_asset']]);
    final text = jsonEncode(result.catalog);
    expect(text, isNot(contains('nota privada')));
    expect(text, isNot(contains('permission_app')));
    // Repetir la carga no cambia nada.
    final again = run(
      [row(audio: 'a.m4a')],
      catalog: jsonEncode(result.catalog),
      files: {'a.m4a': m4a()},
    );
    expect(again.changed, isFalse);
  });

  test('deja fuera lo que no tiene permiso, revisión o datos válidos', () {
    final cases = {
      row(app: ''): 'sin permiso',
      row(status: 'pendiente'): 'revisión pendiente',
      row(status: 'en_duda'): 'en duda',
      row(reviewer: 'h01'): 'otra persona',
      row(pur: ''): 'falta word_pur',
      row(speaker: 'Nombre Real'): 'código como H01',
      row(community: 'Otro pueblo'): 'comunidad no registrada',
      row(category: ''): 'categoría no reconocida',
      row(audio: 'falta.m4a'): 'no se encontró el audio',
    };
    for (final MapEntry(key: line, value: reason) in cases.entries) {
      final result = run([line]);
      expect(result.skipped.single, contains(reason));
      expect(result.changed, isFalse);
    }
    expect(run([row(status: 'pendiente')], pending: true).added, hasLength(1));
  });

  test('retirar el permiso quita la palabra, su voz y su fuente', () {
    final files = {'a.m4a': m4a()};
    final before = run([row(audio: 'a.m4a')], files: files);
    final catalog = jsonEncode(before.catalog);
    // Sin el archivo en este equipo, lo publicado se conserva.
    expect(run([row(audio: 'a.m4a')], catalog: catalog).changed, isFalse);
    final after = run([row(audio: 'a.m4a', app: 'no')], catalog: catalog);
    expect(after.removed, ['nurio-h01-prueba']);
    expect(after.unusedAudio, {'assets/audio/nurio-h01-prueba.m4a'});
    expect(after.catalog['retired_words'], ['nurio-h01-prueba']);
    final back = run(
      [row(audio: 'a.m4a')],
      catalog: jsonEncode(after.catalog),
      files: files,
    );
    expect(back.catalog['retired_words'], isEmpty);
    final original = jsonDecode(seed) as Map<String, dynamic>;
    for (final key in ['words', 'concepts', 'sources']) {
      expect(after.catalog[key], original[key]);
    }
  });

  test(
    'comparte el significado y distingue los que solo cambian de acento',
    () {
      final result = run([
        row(es: 'Ajo'),
        row(es: 'papa'),
        row(es: 'papá', speaker: 'H03'),
      ]);
      expect(
        wordOf(result, 'nurio-h01-ajo')['concept_id'],
        'concept-lathrop-2007-002',
      );
      expect(wordOf(result, 'nurio-h01-papa')['concept_id'], 'concept-papa');
      expect(wordOf(result, 'nurio-h03-papa')['concept_id'], 'concept-papa-2');
      expect(run([row(), row()]).skipped.single, contains('fila repetida'));
    },
  );

  test('borra los datos incrustados sin mover el sonido', () {
    final original = m4a(title: 'Calle Privada 12');
    final clean = cleanAudio('m4a', original);
    expect(clean, hasLength(original.length));
    expect(latin1.decode(clean), isNot(contains('Calle')));
    expect(clean.sublist(clean.length - 3), [1, 2, 3]);
    final mp3 = Uint8List.fromList([
      ...ascii.encode('ID3'), 3, 0, 0, 0, 0, 0, 5, //
      ...ascii.encode('Calle'), 0xff, 0xfb, 9,
    ]);
    expect(cleanAudio('mp3', mp3), [0xff, 0xfb, 9]);
  });

  test('rechaza audio renombrado o que no todos los Android reproducen', () {
    final other = Uint8List.fromList(ascii.encode('OggS nota de voz'));
    for (final extension in ['m4a', 'wav', 'mp3', 'opus']) {
      expect(() => cleanAudio(extension, other), throwsFormatException);
    }
    expect(() => cleanAudio('m4a', m4a(codec: 'alac')), throwsFormatException);
  });

  test('lee CSV de Excel: punto y coma, comillas y marca inicial', () {
    expect(parseCsv('\ufeffa;b\r\n"x;1";"di ""hola"""\r\n'), [
      ['a', 'b'],
      ['x;1', 'di "hola"'],
    ]);
  });
}
