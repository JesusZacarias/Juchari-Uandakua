import 'dart:typed_data';

/// Comprueba el formato real y borra los datos incrustados (título, ubicación,
/// comentarios). Notas de voz puede titular la grabación con el lugar, y tanto
/// la app como el repositorio son públicos. El sonido no cambia.
Uint8List cleanAudio(String extension, Uint8List original) {
  final bytes = Uint8List.fromList(original);
  return switch (extension) {
    'm4a' => _cleanM4a(bytes),
    'wav' => _cleanWav(bytes),
    'mp3' => _cleanMp3(bytes),
    _ => throw const FormatException('el audio debe ser m4a, wav o mp3'),
  };
}

String _tag(Uint8List bytes, int at) => at + 4 > bytes.length
    ? ''
    : String.fromCharCodes(Uint8List.sublistView(bytes, at, at + 4));

void _write(Uint8List bytes, int at, String tag) =>
    bytes.setRange(at, at + 4, tag.codeUnits);

const _notAudio = FormatException(
  'el contenido no corresponde a la extensión; exporta de nuevo la grabación',
);

Uint8List _cleanM4a(Uint8List bytes) {
  if (_tag(bytes, 4) != 'ftyp') throw _notAudio;
  final data = ByteData.sublistView(bytes);
  var hasIndex = false;
  // Se conserva el tamaño de cada bloque: las posiciones del sonido no cambian.
  void walk(int start, int end) {
    var at = start;
    while (at + 8 <= end) {
      var size = data.getUint32(at);
      var header = 8;
      if (size == 1 && at + 16 <= end) {
        size = data.getUint32(at + 8) * 0x100000000 + data.getUint32(at + 12);
        header = 16;
      } else if (size == 0) {
        size = end - at;
      }
      if (size < header || at + size > end) throw _notAudio;
      switch (_tag(bytes, at + 4)) {
        case 'moov':
          hasIndex = true;
          walk(at + header, at + size);
        case 'trak' || 'mdia' || 'minf' || 'stbl':
          walk(at + header, at + size);
        case 'stsd' when at + header + 16 <= at + size:
          if (_tag(bytes, at + header + 12) == 'alac') {
            throw const FormatException(
              'está en calidad sin pérdida, que no todos los Android '
              'reproducen; usa calidad comprimida en Notas de voz',
            );
          }
        case 'udta' || 'meta' || 'uuid':
          _write(bytes, at + 4, 'free');
          bytes.fillRange(at + header, at + size, 0);
      }
      at += size;
    }
  }

  walk(0, bytes.length);
  if (!hasIndex) throw _notAudio;
  return bytes;
}

Uint8List _cleanWav(Uint8List bytes) {
  if (_tag(bytes, 0) != 'RIFF' || _tag(bytes, 8) != 'WAVE') throw _notAudio;
  final data = ByteData.sublistView(bytes);
  var at = 12;
  while (at + 8 <= bytes.length) {
    final size = data.getUint32(at + 4, Endian.little);
    final end = at + 8 + size;
    if (!const ['fmt ', 'data', 'fact'].contains(_tag(bytes, at))) {
      _write(bytes, at, 'JUNK');
      bytes.fillRange(at + 8, end > bytes.length ? bytes.length : end, 0);
    }
    at = end + (size.isOdd ? 1 : 0);
  }
  return bytes;
}

Uint8List _cleanMp3(Uint8List bytes) {
  var start = 0;
  var end = bytes.length;
  if (_tag(bytes, 0).startsWith('ID3') && bytes.length > 10) {
    start =
        10 +
        (bytes[6] << 21 | bytes[7] << 14 | bytes[8] << 7 | bytes[9]) +
        (bytes[5] & 0x10 != 0 ? 10 : 0);
  }
  if (end - start > 128 && _tag(bytes, end - 128).startsWith('TAG')) end -= 128;
  if (start + 2 > end ||
      bytes[start] != 0xff ||
      bytes[start + 1] & 0xe0 != 0xe0) {
    throw _notAudio;
  }
  return Uint8List.sublistView(bytes, start, end);
}
