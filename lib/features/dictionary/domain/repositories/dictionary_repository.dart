import '../entities/word.dart';
import '../entities/category.dart';
import '../entities/example.dart';

abstract class DictionaryRepository {
  Future<List<Word>> getAllWords();
  Future<List<Word>> searchWords(String query, {String? categoryId});
  Future<Word?> getWordById(String id);
  Future<List<Category>> getCategories();
  Future<List<Example>> getExamples(String wordId);
}
