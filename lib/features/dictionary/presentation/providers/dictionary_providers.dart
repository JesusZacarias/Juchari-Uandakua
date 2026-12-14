import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../../domain/entities/word_detail.dart';
import '../../domain/use_cases/get_all_words_use_case.dart';
import '../../domain/use_cases/get_word_by_id_use_case.dart';
import '../../domain/use_cases/search_words_use_case.dart';
import '../../domain/use_cases/get_categories_use_case.dart';
import '../../domain/use_cases/get_word_detail_use_case.dart';
import '../controller/dictionary_controller.dart';
import '../controller/states/dictionary_state.dart';

// Los contratos pueden sustituirse en pruebas sin modificar ninguna pantalla.
final dictionaryRepositoryProvider = Provider<DictionaryRepository>(
  (ref) => sl(),
);
final dictionaryControllerProvider = StateNotifierProvider.autoDispose
    .family<DictionaryController, DictionaryState, String>((ref, query) {
      final repo = ref.watch(dictionaryRepositoryProvider);
      return DictionaryController(
        GetAllWordsUseCase(repo),
        SearchWordsUseCase(repo),
        GetWordByIdUseCase(repo),
        GetCategoriesUseCase(repo),
      )..initialize(query: query);
    });
final wordDetailProvider = FutureProvider.autoDispose
    .family<WordDetail?, String>(
      (ref, id) =>
          GetWordDetailUseCase(ref.watch(dictionaryRepositoryProvider))(id),
    );
