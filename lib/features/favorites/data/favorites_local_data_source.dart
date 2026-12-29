import 'package:sqflite/sqlite_api.dart';
import '../../dictionary/domain/entities/word.dart';
import '../../dictionary/data/data_sources/word_query.dart';
import '../../dictionary/data/models/word_model.dart';

class FavoritesLocalDataSource {
  final Database database;
  FavoritesLocalDataSource(this.database);
  Future<List<Word>> getFavorites() async => (await database.rawQuery(
    '$wordSelect INNER JOIN favorites f ON f.word_id = w.id '
    'ORDER BY f.created_at DESC, w.word_pur ASC',
  )).map(WordModel.fromMap).toList();
  Future<void> setFavorite(String wordId, bool favorite) async {
    if (wordId.trim().isEmpty) throw ArgumentError('ID requerido');
    if (favorite) {
      // IGNORE solo evita duplicados; una referencia inexistente sigue fallando.
      await database.insert('favorites', {
        'word_id': wordId,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await database.delete(
        'favorites',
        where: 'word_id = ?',
        whereArgs: [wordId],
      );
    }
  }
}
