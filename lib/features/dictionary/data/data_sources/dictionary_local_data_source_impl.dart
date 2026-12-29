import 'package:sqflite/sqlite_api.dart';
import '../../../../core/text/search_text.dart';
import 'dictionary_local_data_source.dart';
import 'word_query.dart';
import '../models/word_model.dart';
import '../models/category_model.dart';
import '../models/example_model.dart';

class DictionaryLocalDataSourceImpl implements DictionaryLocalDataSource {
  final Database db;
  DictionaryLocalDataSourceImpl(this.db);
  @override
  Future<List<WordModel>> getAllWords() => searchWords('');
  @override
  Future<WordModel?> getWordById(String id) async {
    final rows = await db.rawQuery('$wordSelect WHERE w.id = ?', [id]);
    return rows.isEmpty ? null : WordModel.fromMap(rows.first);
  }

  @override
  Future<List<WordModel>> searchWords(
    String query, {
    String? categoryId,
  }) async {
    final term = normalizeForSearch(query);
    // Solo signos ignorados: no equivale a pedir todo el catálogo.
    if (term.isEmpty && query.trim().isNotEmpty) return [];
    // instr compara texto literal: % y _ no actúan como comodines.
    final rows = await db.rawQuery(
      '$wordSelect '
      'WHERE (instr(w.search_pur, ?) > 0 OR instr(c.search_es, ?) > 0) '
      '${categoryId == null ? '' : 'AND c.category_id = ? '}'
      'ORDER BY w.word_pur ASC, w.id ASC',
      [term, term, ?categoryId],
    );
    final words = rows.map(WordModel.fromMap).toList();
    // Quien escribe la grafía exacta la encuentra antes que las aproximadas.
    final literal = query.trim().toLowerCase();
    bool isLiteral(WordModel word) =>
        word.wordPur.toLowerCase().contains(literal) ||
        word.wordEs.toLowerCase().contains(literal);
    return [
      ...words.where(isLiteral),
      ...words.where((word) => !isLiteral(word)),
    ];
  }

  @override
  Future<List<CategoryModel>> getCategories() async => (await db.query(
    'categories',
    orderBy: 'name_es ASC',
  )).map(CategoryModel.fromMap).toList();
  @override
  Future<List<ExampleModel>> getExamples(String wordId) async =>
      (await db.query(
        'examples',
        where: 'word_id = ?',
        whereArgs: [wordId],
        orderBy: 'id ASC',
      )).map(ExampleModel.fromMap).toList();
}
