import 'package:flutter_riverpod/legacy.dart';
import '../../domain/use_cases/get_all_words_use_case.dart';
import '../../domain/use_cases/get_word_by_id_use_case.dart';
import '../../domain/use_cases/search_words_use_case.dart';
import '../../domain/use_cases/get_categories_use_case.dart';
import 'states/dictionary_state.dart';

class DictionaryController extends StateNotifier<DictionaryState> {
  final GetAllWordsUseCase getAllWordsUseCase;
  final SearchWordsUseCase searchWordsUseCase;
  final GetWordByIdUseCase getWordByIdUseCase;
  final GetCategoriesUseCase getCategoriesUseCase;
  int _request = 0;
  DictionaryController(
    this.getAllWordsUseCase,
    this.searchWordsUseCase,
    this.getWordByIdUseCase,
    this.getCategoriesUseCase,
  ) : super(const DictionaryState());

  Future<void> initialize({String? query}) async {
    final ticket = ++_request;
    state = state.copyWith(isLoading: true, query: query);
    try {
      final categories = await getCategoriesUseCase();
      if (!mounted) return;
      state = state.copyWith(categories: categories, error: state.error);
      if (ticket != _request) return;
      final words = await searchWordsUseCase(
        query: state.query,
        categoryId: state.categoryId,
      );
      if (!mounted || ticket != _request) return;
      state = state.copyWith(
        categories: categories,
        words: words,
        isLoading: false,
      );
    } catch (_) {
      if (mounted && ticket == _request) {
        state = state.copyWith(
          isLoading: false,
          error: 'No pudimos cargar el diccionario.',
        );
      }
    }
  }

  Future<void> loadAllwords() => initialize(query: '');
  Future<void> selectCategory(String? id) async {
    state = state.copyWith(categoryId: id, clearCategory: id == null);
    await searchWord(state.query);
  }

  Future<void> searchWord(String query) async {
    final ticket = ++_request;
    state = state.copyWith(isLoading: true, query: query.trim());
    try {
      final words = await searchWordsUseCase(
        query: state.query,
        categoryId: state.categoryId,
      );
      // Solo la solicitud más reciente puede publicar resultados.
      if (mounted && ticket == _request) {
        state = state.copyWith(words: words, isLoading: false);
      }
    } catch (_) {
      if (mounted && ticket == _request) {
        state = state.copyWith(
          isLoading: false,
          error: 'No pudimos completar la búsqueda.',
        );
      }
    }
  }
}
