import 'package:flutter_riverpod/legacy.dart';
import '../../dictionary/domain/entities/word.dart';
import '../domain/favorites_actions.dart';

class FavoritesState {
  final List<Word> words;
  final bool isLoading;
  final bool initialized;
  final String? error;
  final Set<String> pending;
  const FavoritesState({
    this.words = const [],
    this.isLoading = false,
    this.initialized = false,
    this.error,
    this.pending = const {},
  });
  Set<String> get ids => words.map((w) => w.id).toSet();
}

class FavoritesController extends StateNotifier<FavoritesState> {
  final FavoritesActions actions;
  int _revision = 0;
  FavoritesController(this.actions) : super(const FavoritesState());
  Future<void> load() async {
    if (state.pending.isNotEmpty) return;
    final ticket = ++_revision;
    state = FavoritesState(
      words: state.words,
      isLoading: true,
      initialized: state.initialized,
      pending: state.pending,
    );
    try {
      final words = await actions.load();
      if (mounted && ticket == _revision) {
        state = FavoritesState(
          words: List.unmodifiable(words),
          initialized: true,
          pending: state.pending,
        );
      }
    } catch (_) {
      if (mounted && ticket == _revision) {
        state = FavoritesState(
          words: state.words,
          initialized: state.initialized,
          pending: state.pending,
          error: 'No pudimos cargar tus favoritos.',
        );
      }
    }
  }

  Future<bool> toggle(Word word) async {
    if (state.pending.contains(word.id) ||
        !state.initialized ||
        state.isLoading) {
      return false;
    }
    final favorite = !state.ids.contains(word.id);
    final pending = {...state.pending, word.id};
    state = FavoritesState(
      words: state.words,
      initialized: true,
      pending: pending,
    );
    try {
      await actions.set(word.id, favorite);
      if (!mounted) return true;
      // Confirmamos primero SQLite; solo entonces cambiamos el estado visible.
      final words = state.words.where((w) => w.id != word.id).toList();
      if (favorite) words.insert(0, word);
      state = FavoritesState(
        words: List.unmodifiable(words),
        initialized: true,
        pending: {...state.pending}..remove(word.id),
      );
      return true;
    } catch (_) {
      if (mounted) {
        state = FavoritesState(
          words: state.words,
          initialized: true,
          pending: {...state.pending}..remove(word.id),
          error: 'No pudimos guardar el cambio. Inténtalo de nuevo.',
        );
      }
      return false;
    }
  }
}
