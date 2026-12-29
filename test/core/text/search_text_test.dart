import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/text/search_text.dart';

void main() {
  test('ignora acentos, diéresis, mayúsculas y tipos de apóstrofo', () {
    expect(normalizeForSearch(' ÁRBOL '), 'arbol');
    expect(normalizeForSearch('ajusï'), 'ajusi');
    for (final text in ["P'urhépecha", 'P’urhépecha', 'Pʼurhépecha']) {
      expect(normalizeForSearch(text), 'purhepecha');
    }
  });
  test('trata igual los acentos compuestos y descompuestos', () {
    expect(normalizeForSearch('a\u0301rbol'), 'arbol');
    expect(normalizeForSearch('an\u0303o'), 'año');
    expect(normalizeForSearch('año'), 'año');
  });
}
