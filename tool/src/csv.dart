/// Lee un CSV con comillas. Acepta coma o punto y coma, porque Excel en español
/// puede guardar con cualquiera de los dos.
List<List<String>> parseCsv(String text) {
  if (text.startsWith('\ufeff')) text = text.substring(1);
  final header = text.split('\n').first;
  final separator =
      ';'.allMatches(header).length > ','.allMatches(header).length ? ';' : ',';
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  void endCell() {
    row.add(cell.toString().trim());
    cell.clear();
  }

  void endRow() {
    endCell();
    rows.add(row);
    row = [];
  }

  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quoted) {
      if (char != '"') {
        cell.write(char);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (char == '"') {
      quoted = true;
    } else if (char == separator) {
      endCell();
    } else if (char == '\n') {
      endRow();
    } else if (char != '\r') {
      cell.write(char);
    }
  }
  if (quoted) throw const FormatException('Hay comillas sin cerrar en el CSV.');
  if (cell.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}
