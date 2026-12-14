import 'package:sqflite/sqlite_api.dart';
import 'dictionary_local_data_source.dart';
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
    final rows = await db.query(
      'words',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : WordModel.fromMap(rows.first);
  }

  @override
  Future<List<WordModel>> searchWords(
    String query, {
    String? categoryId,
  }) async {
    final rows = await db.query(
      'words',
      where: categoryId == null ? null : 'category_id = ?',
      whereArgs: categoryId == null ? null : [categoryId],
      orderBy: 'word_pur ASC',
    );
    final term = query.trim().toLowerCase();
    // SQLite NOCASE solo cubre ASCII. Este catálogo pequeño usa el case folding
    // de Dart y búsqueda literal: conserva ï, acentos y apóstrofos; % no es comodín.
    // Para un corpus grande, medir y añadir un índice normalizado con migración.
    return rows
        .map(WordModel.fromMap)
        .where(
          (word) =>
              word.wordPur.toLowerCase().contains(term) ||
              word.wordEs.toLowerCase().contains(term),
        )
        .toList();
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
