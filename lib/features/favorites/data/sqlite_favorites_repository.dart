import 'package:sqflite/sqlite_api.dart';
import '../../dictionary/domain/entities/word.dart';
import '../domain/favorites_repository.dart';
import 'favorites_local_data_source.dart';

class SqliteFavoritesRepository implements FavoritesRepository {
  final FavoritesLocalDataSource source;
  SqliteFavoritesRepository(Database database)
    : source = FavoritesLocalDataSource(database);
  @override
  Future<List<Word>> getFavorites() => source.getFavorites();
  @override
  Future<void> setFavorite(String wordId, bool favorite) =>
      source.setFavorite(wordId, favorite);
}
