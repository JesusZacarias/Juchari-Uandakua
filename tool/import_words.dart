// Pasa la hoja de captura y sus grabaciones a la app.
//
//   dart run tool/import_words.dart docs/content/privado/piloto-nurio.csv
//
// --revisar         muestra el resultado sin cambiar archivos.
// --con-pendientes  incluye palabras sin revisar, solo para probar en tu
//                   teléfono. No subas ese resultado a GitHub.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'src/word_importer.dart';

const _catalogPath = 'assets/content/catalog.json';
const _meanings = 'docs/content/significados-base.csv';
const _recordings = 'docs/content/privado/audios';
const _options = {'--revisar', '--con-pendientes'};

void main(List<String> arguments) {
  final paths = arguments.where((item) => !item.startsWith('--')).toList();
  final options = arguments.where((item) => item.startsWith('--')).toSet();
  if (paths.length != 1 || !_options.containsAll(options)) {
    stderr.writeln(
      'Uso: dart run tool/import_words.dart <hoja.csv> '
      '[--revisar] [--con-pendientes]',
    );
    exitCode = 64;
    return;
  }
  try {
    _run(paths.single, options);
  } on FormatException catch (error) {
    stderr.writeln('No se cambió nada. ${error.message}');
    exitCode = 1;
  } on FileSystemException catch (error) {
    stderr.writeln('No se pudo usar ${error.path}: ${error.message}');
    exitCode = 1;
  }
}

void _run(String sheet, Set<String> options) {
  final String csv;
  try {
    csv = utf8.decode(File(sheet).readAsBytesSync());
  } on FormatException {
    throw const FormatException('Guarda la hoja como "CSV UTF-8".');
  }
  final folder = Directory(_recordings);
  final recordings = <String, File>{};
  if (folder.existsSync()) {
    for (final file in folder.listSync(recursive: true).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (recordings.containsKey(name)) {
        throw FormatException('Hay dos grabaciones llamadas $name.');
      }
      recordings[name] = file;
    }
  }
  final includePending = options.contains('--con-pendientes');
  final result = importWords(
    catalogJson: File(_catalogPath).readAsStringSync(),
    meaningsCsv: File(_meanings).readAsStringSync(),
    csv: csv,
    readAudio: (name) => recordings[name]?.readAsBytesSync(),
    now: DateTime.now(),
    includePending: includePending,
  );

  void report(String title, List<String> items) {
    if (items.isEmpty) return;
    stdout.writeln('$title: ${items.length}');
    for (final item in items) {
      stdout.writeln('  - $item');
    }
  }

  report('Agregadas', result.added);
  report('Actualizadas', result.updated);
  report('Retiradas de la app', result.removed);
  report('Fuera de la app', result.skipped);
  if (options.contains('--revisar')) {
    stdout.writeln('Solo revisión: no se cambió ningún archivo.');
    return;
  }
  var copied = 0;
  for (final MapEntry(key: path, value: bytes) in result.audio.entries) {
    if (_writeIfDifferent(File(path), bytes)) copied++;
  }
  if (copied > 0) stdout.writeln('Grabaciones copiadas: $copied');
  if (result.changed) {
    File(_catalogPath).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(result.catalog)}\n',
    );
  }
  for (final path in result.unusedAudio) {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
  }
  stdout.writeln(
    result.changed ? 'Catálogo actualizado.' : 'El catálogo no cambió.',
  );
  if (includePending) {
    stdout.writeln('Incluye palabras sin revisar: no lo subas a GitHub.');
  }
}

bool _writeIfDifferent(File file, Uint8List bytes) {
  if (file.existsSync() &&
      base64Encode(file.readAsBytesSync()) == base64Encode(bytes)) {
    return false;
  }
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
  return true;
}
