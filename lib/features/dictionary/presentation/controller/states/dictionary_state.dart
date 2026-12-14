import '../../../domain/entities/word.dart';
import '../../../domain/entities/category.dart';

class DictionaryState {
  final List<Word> words;
  final List<Category> categories;
  final bool isLoading;
  final String? error;
  final String query;
  final String? categoryId;
  const DictionaryState({
    this.words = const [],
    this.categories = const [],
    this.isLoading = false,
    this.error,
    this.query = '',
    this.categoryId,
  });
  DictionaryState copyWith({
    List<Word>? words,
    List<Category>? categories,
    bool? isLoading,
    String? error,
    String? query,
    String? categoryId,
    bool clearCategory = false,
  }) => DictionaryState(
    words: words == null ? this.words : List.unmodifiable(words),
    categories: categories == null
        ? this.categories
        : List.unmodifiable(categories),
    isLoading: isLoading ?? this.isLoading,
    error: error,
    query: query ?? this.query,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
  );
}
