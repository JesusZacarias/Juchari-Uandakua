import '../../dictionary/domain/entities/word.dart';
import 'favorites_repository.dart';

/// Operaciones de favoritos; centraliza validación sin crear una clase por línea.
class FavoritesActions {
  final FavoritesRepository repository;
  FavoritesActions(this.repository);
  Future<List<Word>> load() => repository.getFavorites();
  Future<void> set(String id, bool favorite) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id', 'ID requerido');
    return repository.setFavorite(id, favorite);
  }
}
