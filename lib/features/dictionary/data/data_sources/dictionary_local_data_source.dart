import '../models/word_model.dart';
import '../models/category_model.dart';
import '../models/example_model.dart';

abstract class DictionaryLocalDataSource {
  Future<List<WordModel>> searchWords(String query, {String? categoryId});
  Future<WordModel?> getWordById(String id);
  Future<List<WordModel>> getAllWords();
  Future<List<WordModel>> getWordsByConcept(String conceptId);
  Future<List<CategoryModel>> getCategories();
  Future<List<ExampleModel>> getExamples(String wordId);
}
