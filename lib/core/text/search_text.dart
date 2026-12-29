const _plain = {
  'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', //
  'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
  'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
  'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o',
  'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
};
final _ignored = RegExp('[\u0300-\u036f\'’‘ʼ´`]');
final _spaces = RegExp(r'\s+');

/// Copia para buscar sin acentos ni apóstrofos. Nunca se muestra al usuario:
/// la grafía original se conserva aparte. La ñ sigue siendo una letra distinta.
String normalizeForSearch(String text) => text
    .toLowerCase()
    .replaceAll('n\u0303', 'ñ')
    .split('')
    .map((char) => _plain[char] ?? char)
    .join()
    .replaceAll(_ignored, '')
    .replaceAll(_spaces, ' ')
    .trim();
