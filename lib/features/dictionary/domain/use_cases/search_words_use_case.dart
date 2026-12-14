import '../entities/word.dart';
import '../repositories/dictionary_repository.dart';

class SearchWordsUseCase {
  final DictionaryRepository dictionaryRepository;
  SearchWordsUseCase(this.dictionaryRepository);
  Future<List<Word>> call({required String query, String? categoryId}) =>
      dictionaryRepository.searchWords(query.trim(), categoryId: categoryId);
}
