import '../entities/word_detail.dart';
import '../repositories/dictionary_repository.dart';

class GetWordDetailUseCase {
  final DictionaryRepository repository;
  GetWordDetailUseCase(this.repository);
  Future<WordDetail?> call(String id) async {
    final word = await repository.getWordById(id);
    if (word == null) return null;
    final categories = await repository.getCategories();
    final category = categories
        .where((item) => item.id == word.categoryId)
        .firstOrNull;
    final forms = await repository.getWordsByConcept(word.conceptId);
    return WordDetail(
      word,
      category,
      await repository.getExamples(id),
      otherForms: forms.where((form) => form.id != id).toList(),
    );
  }
}
