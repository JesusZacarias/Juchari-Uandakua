import '../entities/category.dart';
import '../repositories/dictionary_repository.dart';

class GetCategoriesUseCase {
  final DictionaryRepository repository;
  GetCategoriesUseCase(this.repository);
  Future<List<Category>> call() => repository.getCategories();
}
