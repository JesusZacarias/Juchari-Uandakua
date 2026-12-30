import '../entities/word.dart';
import '../entities/category.dart';
import '../entities/example.dart';

abstract class DictionaryRepository {
  Future<List<Word>> getAllWords();
  Future<List<Word>> searchWords(String query, {String? categoryId});
  Future<Word?> getWordById(String id);

  /// Todas las formas de decir un mismo significado.
  Future<List<Word>> getWordsByConcept(String conceptId);
  Future<List<Category>> getCategories();
  Future<List<Example>> getExamples(String wordId);
}
