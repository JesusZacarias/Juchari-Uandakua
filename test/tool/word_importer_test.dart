import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import '../../tool/src/audio_file.dart';
import '../../tool/src/csv.dart';
import '../../tool/src/word_importer.dart';

const header =
    'id,word_es,word_pur,origin,distinct_form,phonetic,community,speaker_code,'
    'audio_file,review_status,reviewer_code,reviewer_community,confirm_source,'
    'confirm_page,permission_app,category,notes';
const meanings =
    'id,tema,significado,aclaracion\n'
    'agua,Naturaleza,agua,\n'
    'manana-antes,Tiempo,mañana,parte del día\n'
    'manana-despues,Tiempo,mañana,día siguiente\n';

/// Textos sintéticos: no representan datos lingüísticos.
String row({
  String id = '',
  String es = 'agua',
  String pur = 'texto a',
  String origin = '',
  String distinct = '',
  String community = 'Nurio',
  String speaker = 'H01',
  String audio = '',
  String status = 'revisada',
  String reviewer = 'H09',
  String? reviewerCommunity,
  String book = '',
  String page = '',
  String app = 'si',
  String category = '',
}) =>
    '$id,$es,$pur,$origin,$distinct,,$community,$speaker,$audio,$status,'
    '$reviewer,${reviewerCommunity ?? community},$book,$page,$app,$category,'
    'nota privada';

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
    ImportResult? after,
    Map<String, Uint8List> files = const {},
    bool pending = false,
  }) => importWords(
    catalogJson: after == null ? seed : jsonEncode(after.catalog),
    meaningsCsv: meanings,
    csv: [header, ...rows].join('\n'),
    readAudio: (name) => files[name],
    now: DateTime.utc(2026, 12, 30),
    includePending: pending,
  );
  List<Map<String, dynamic>> table(ImportResult result, String key) =>
      (result.catalog[key] as List).cast<Map<String, dynamic>>();
  List<Map<String, dynamic>> newWords(ImportResult result) => table(
    result,
    'words',
  ).where((word) => !(word['id'] as String).startsWith('lathrop')).toList();
  Map<String, dynamic> testimony(ImportResult result, String id) =>
      table(result, 'testimonies').singleWhere((item) => item['id'] == id);

  test('agrega una palabra confirmada, con su voz y sin datos privados', () {
    final files = {'a.m4a': m4a()};
    final result = run([row(audio: 'a.m4a', origin: 'prestamo')], files: files);
    expect(result.added, ['nurio-h01-agua']);
    expect(newWords(result).single['origin'], 'prestamo');
    final item = testimony(result, 'nurio-h01-agua');
    expect(item['community_id'], '160650006');
    expect(item['audio_asset'], 'assets/audio/nurio-h01-agua.m4a');
    expect(result.audio.keys, [item['audio_asset']]);
    final text = jsonEncode(result.catalog);
    expect(text, isNot(contains('nota privada')));
    expect(text, isNot(contains('permission_app')));
    // Repetir la carga no cambia nada.
    final again = run(
      [row(audio: 'a.m4a', origin: 'prestamo')],
      after: result,
      files: files,
    );
    expect(again.changed, isFalse);
    expect(again.updated, isEmpty);
  });

  test('dos pueblos: igual es una forma, distinto son dos', () {
    const tanaco = 'Santa Cruz Tanaco';
    final same = run([row(), row(community: tanaco, speaker: 'H02')]);
    expect(newWords(same), hasLength(1));
    expect(same.added, hasLength(2));
    final other = run([
      row(),
      row(community: tanaco, speaker: 'H02', pur: 'otra forma'),
    ]);
    expect(newWords(other), hasLength(2));
    expect(
      {for (final word in newWords(other)) word['concept_id']},
      {'concept-agua'},
    );
  });

  test('una escritura muy parecida la decide una persona', () {
    final first = run([row(pur: 'textó')]);
    const speaker = 'H03';
    final similar = run([row(pur: 'téxto', speaker: speaker)], after: first);
    expect(similar.skipped.single, contains('muy parecida a "textó"'));
    final distinct = run([
      row(pur: 'téxto', speaker: speaker, distinct: 'si'),
    ], after: first);
    expect(newWords(distinct), hasLength(2));
    // Letra compuesta y tipo de apóstrofo no crean otra forma.
    final invisible = run([
      row(pur: "p'exto\u0301"),
      row(pur: 'p’extó', speaker: speaker),
    ]);
    expect(newWords(invisible).single['word_pur'], 'p’extó');
  });

  test('corregir la escritura conserva el identificador de la palabra', () {
    final first = run([row(pur: 'texto')]);
    final fixed = run([row(pur: 'textó')], after: first);
    expect(newWords(fixed).single['id'], newWords(first).single['id']);
    expect(newWords(fixed).single['word_pur'], 'textó');
    // Si otra persona respalda la forma, la corrección no se la cambia.
    final shared = run([row(), row(speaker: 'H03')]);
    final moved = run([row(pur: 'otra forma')], after: shared);
    expect(newWords(moved), hasLength(2));
  });

  test('confirma alguien del mismo pueblo o un libro', () {
    final outsider = run([row(reviewerCommunity: 'Santa Cruz Tanaco')]);
    expect(outsider.skipped.single, contains('misma comunidad'));
    final book = run([row(reviewer: '', book: 'lathrop-2007', page: '3')]);
    final item = testimony(book, 'nurio-h01-agua-libro');
    expect(item['community_id'], isNull);
    expect(item['source_page'], 3);
    expect(
      run([row(book: 'voz-nurio-h01')]).skipped.single,
      contains('libro no registrado'),
    );
  });

  test('deja fuera lo que no tiene permiso, revisión o datos válidos', () {
    final cases = {
      row(app: ''): 'sin permiso',
      row(status: 'pendiente'): 'revisión pendiente',
      row(status: 'en_duda'): 'en duda',
      row(reviewer: 'h01'): 'otra persona',
      row(pur: ''): 'falta word_pur',
      row(origin: 'latin'): 'origin debe ser',
      row(speaker: 'Nombre Real'): 'código como H01',
      row(community: 'Otro pueblo'): 'comunidad no registrada',
      row(es: 'fuera de la lista'): 'categoría no reconocida',
      row(es: 'mañana'): 'manana-antes, manana-despues',
      row(audio: 'falta.m4a'): 'no se encontró el audio',
    };
    for (final MapEntry(key: line, value: reason) in cases.entries) {
      final result = run([line]);
      expect(result.skipped.single, contains(reason));
      expect(result.changed, isFalse);
    }
    expect(run([row(status: 'pendiente')], pending: true).added, hasLength(1));
    expect(run([row(), row()]).skipped.single, contains('fila repetida'));
  });

  test('retirar el permiso quita solo el testimonio de esa persona', () {
    final files = {'a.m4a': m4a()};
    final before = run([
      row(audio: 'a.m4a'),
      row(speaker: 'H03'),
    ], files: files);
    // Sin el archivo en este equipo, lo publicado se conserva.
    expect(run([row(audio: 'a.m4a')], after: before).changed, isFalse);
    final one = run([row(audio: 'a.m4a', app: 'no')], after: before);
    expect(one.removed, ['nurio-h01-agua']);
    expect(one.unusedAudio, {'assets/audio/nurio-h01-agua.m4a'});
    expect(newWords(one), hasLength(1));
    expect(one.catalog.containsKey('retired_words'), isFalse);
    final none = run([row(speaker: 'H03', app: 'no')], after: one);
    expect(none.catalog['retired_words'], [newWords(before).single['id']]);
    final original = jsonDecode(seed) as Map<String, dynamic>;
    for (final key in [
      'words', 'testimonies', 'concepts', 'categories', 'sources', //
    ]) {
      expect(none.catalog[key], original[key]);
    }
  });

  test('usa la lista base y distingue significados por su aclaración', () {
    final result = run([
      row(es: 'manana-antes'),
      row(es: 'mañana (día siguiente)'),
      row(es: 'Ajo'),
    ]);
    expect(result.added, hasLength(3));
    expect(
      table(result, 'concepts').map((item) => item['meaning_es']),
      containsAll(['mañana (parte del día)', 'mañana (día siguiente)']),
    );
    expect(
      table(result, 'categories').map((item) => item['id']),
      contains('tema-tiempo'),
    );
    expect(newWords(result).last['concept_id'], 'concept-lathrop-2007-002');
  });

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
