import 'package:juchari_uandakua/features/dictionary/domain/entities/category.dart';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/features/dictionary/domain/entities/word.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/get_all_words_use_case.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/get_word_by_id_use_case.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/search_words_use_case.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/get_categories_use_case.dart';
import 'package:juchari_uandakua/features/dictionary/presentation/controller/dictionary_controller.dart';
import '../../../support/fake_repositories.dart';

class SlowCategoriesRepository extends FakeDictionaryRepository {
  final categoriesReady = Completer<List<Category>>();
  @override
  Future<List<Category>> getCategories() => categoriesReady.future;
}

void main() {
  test('buscar durante el arranque no pierde las categorías', () async {
    final repo = SlowCategoriesRepository();
    final c = DictionaryController(
      GetAllWordsUseCase(repo),
      SearchWordsUseCase(repo),
      GetWordByIdUseCase(repo),
      GetCategoriesUseCase(repo),
    );
    addTearDown(c.dispose);
    final initializing = c.initialize();
    await c.searchWord('ajo');
    repo.categoriesReady.complete([TestCategory('nature', 'Naturaleza')]);
    await initializing;
    expect(c.state.words.single.wordEs, 'ajo');
    expect(c.state.categories.single.id, 'nature');
  });
  late FakeDictionaryRepository repository;
  late DictionaryController controller;
  setUp(() {
    repository = FakeDictionaryRepository();
    controller = DictionaryController(
      GetAllWordsUseCase(repository),
      SearchWordsUseCase(repository),
      GetWordByIdUseCase(repository),
      GetCategoriesUseCase(repository),
    );
  });
  tearDown(() => controller.dispose());
  test('carga categorías desde el repositorio y filtra palabras', () async {
    await controller.initialize();
    expect(controller.state.words, hasLength(2));
    expect(controller.state.categories, hasLength(2));
    await controller.selectCategory('daily');
    expect(controller.state.words.single.wordEs, 'calle');
  });
  test('la última búsqueda gana aunque la anterior termine después', () async {
    repository.requests['a'] = Completer<List<Word>>();
    repository.requests['ajo'] = Completer<List<Word>>();
    final old = controller.searchWord('a');
    final latest = controller.searchWord('ajo');
    repository.requests['ajo']!.complete([sampleWords.first]);
    await latest;
    repository.requests['a']!.complete(sampleWords);
    await old;
    expect(controller.state.words.single.wordEs, 'ajo');
    expect(controller.state.query, 'ajo');
  });
  test('permite reintentar después de un error', () async {
    repository.fail = true;
    await controller.initialize();
    expect(controller.state.error, isNotNull);
    repository.fail = false;
    await controller.initialize();
    expect(controller.state.error, isNull);
    expect(controller.state.words, hasLength(2));
  });
  test('una respuesta posterior a dispose no publica estado', () async {
    final other = DictionaryController(
      GetAllWordsUseCase(repository),
      SearchWordsUseCase(repository),
      GetWordByIdUseCase(repository),
      GetCategoriesUseCase(repository),
    );
    repository.requests['slow'] = Completer<List<Word>>();
    final pending = other.searchWord('slow');
    other.dispose();
    repository.requests['slow']!.complete([]);
    await expectLater(pending, completes);
  });
}
