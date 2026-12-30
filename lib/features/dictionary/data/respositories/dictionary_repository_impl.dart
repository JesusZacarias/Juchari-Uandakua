import '../data_sources/dictionary_local_data_source.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/example.dart';
import '../../domain/repositories/dictionary_repository.dart';

class DictionaryRepositoryImpl implements DictionaryRepository {
  final DictionaryLocalDataSource dictionaryLocalDataSource;
  DictionaryRepositoryImpl(this.dictionaryLocalDataSource);
  @override
  Future<List<Word>> getAllWords() => dictionaryLocalDataSource.getAllWords();
  @override
  Future<Word?> getWordById(String id) =>
      dictionaryLocalDataSource.getWordById(id);
  @override
  Future<List<Word>> getWordsByConcept(String conceptId) =>
      dictionaryLocalDataSource.getWordsByConcept(conceptId);
  @override
  Future<List<Word>> searchWords(String query, {String? categoryId}) =>
      dictionaryLocalDataSource.searchWords(query, categoryId: categoryId);
  @override
  Future<List<Category>> getCategories() =>
      dictionaryLocalDataSource.getCategories();
  @override
  Future<List<Example>> getExamples(String wordId) =>
      dictionaryLocalDataSource.getExamples(wordId);
}
