import 'package:juchari_uandakua/features/credits/domain/content_credits.dart';
import 'dart:async';
import 'package:juchari_uandakua/features/dictionary/domain/entities/word.dart';
import 'package:juchari_uandakua/features/dictionary/domain/entities/category.dart';
import 'package:juchari_uandakua/features/dictionary/domain/entities/example.dart';
import 'package:juchari_uandakua/features/dictionary/domain/repositories/dictionary_repository.dart';
import 'package:juchari_uandakua/features/favorites/domain/favorites_repository.dart';

class TestWord extends Word {
  TestWord(
    String id,
    String pur,
    String es,
    String category, {
    super.origin,
    super.testimonies,
    String? conceptId,
  }) : super(
         id: id,
         wordPur: pur,
         wordEs: es,
         categoryId: category,
         conceptId: conceptId ?? 'concept-$id',
       );
}

class TestCategory extends Category {
  TestCategory(String id, String name)
    : super(id: id, nameEs: name, namePur: '');
}

final sampleWords = <Word>[
  TestWord('one', 'ajusï', 'ajo', 'nature'),
  TestWord('two', 'ambokuta', 'calle', 'daily'),
];

class FakeDictionaryRepository implements DictionaryRepository {
  FakeDictionaryRepository([List<Word>? words]) : words = words ?? sampleWords;
  final List<Word> words;
  bool fail = false;
  final requests = <String, Completer<List<Word>>>{};
  @override
  Future<List<Word>> getAllWords() => searchWords('');
  @override
  Future<List<Word>> searchWords(String query, {String? categoryId}) async {
    if (fail) throw StateError('Fallo de lectura');
    if (requests.containsKey(query)) return requests[query]!.future;
    return words
        .where(
          (w) =>
              (categoryId == null || w.categoryId == categoryId) &&
              (w.wordPur.contains(query) || w.wordEs.contains(query)),
        )
        .toList();
  }

  @override
  Future<Word?> getWordById(String id) async {
    if (fail) throw StateError('Fallo de lectura');
    return words.where((w) => w.id == id).firstOrNull;
  }

  @override
  Future<List<Word>> getWordsByConcept(String conceptId) async =>
      words.where((w) => w.conceptId == conceptId).toList();

  @override
  Future<List<Category>> getCategories() async {
    if (fail) throw StateError('Fallo de lectura');
    return [
      TestCategory('nature', 'Naturaleza'),
      TestCategory('daily', 'Vida cotidiana'),
    ];
  }

  @override
  Future<List<Example>> getExamples(String wordId) async => [];
}

class FakeFavoritesRepository implements FavoritesRepository {
  final ids = <String>{};
  bool fail = false;
  @override
  Future<List<Word>> getFavorites() async {
    if (fail) throw StateError('Fallo de favoritos');
    return sampleWords.where((word) => ids.contains(word.id)).toList();
  }

  @override
  Future<void> setFavorite(String wordId, bool favorite) async {
    if (fail) throw StateError('Fallo de guardado');
    if (favorite) {
      ids.add(wordId);
    } else {
      ids.remove(wordId);
    }
  }
}

class FakeCreditsRepository implements CreditsRepository {
  @override
  Future<ContentCredits> load() async {
    const source = ContentSource(
      id: 'test-source',
      title: 'Fuente de prueba',
      author: 'Maxwell Lathrop',
      publisher: 'Editorial de prueba',
      edition: 'Edición de prueba',
      url: 'https://example.com',
    );
    return const ContentCredits(
      [source],
      {
        'one': [WordReference(source, 1)],
      },
    );
  }
}
