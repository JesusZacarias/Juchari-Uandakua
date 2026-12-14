import '../../dictionary/domain/entities/word.dart';

abstract class FavoritesRepository {
  Future<List<Word>> getFavorites();
  Future<void> setFavorite(String wordId, bool favorite);
}
