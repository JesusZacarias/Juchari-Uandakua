import 'package:sqflite/sqlite_api.dart';
import '../models/word_model.dart';

/// Lee palabras con su significado y sus testimonios en una sola consulta.
/// Alias para [clause] y [order]: w = words, c = concepts, t = testimonies.
Future<List<WordModel>> queryWords(
  DatabaseExecutor db, {
  String clause = '',
  List<Object?> args = const [],
  String order = 'w.word_pur ASC, w.id ASC',
}) async {
  final rows = await db.rawQuery(
    'SELECT w.id, w.word_pur, w.phonetic, w.origin, w.create_at, w.concept_id, '
    'c.meaning_es AS word_es, c.category_id, '
    't.id AS testimony_id, t.community_id, t.audio_asset, t.review_status, '
    'm.name AS community_name, m.region_id, r.name AS region_name '
    'FROM words w '
    'INNER JOIN concepts c ON c.id = w.concept_id '
    'LEFT JOIN testimonies t ON t.word_id = w.id '
    'LEFT JOIN communities m ON m.id = t.community_id '
    'LEFT JOIN regions r ON r.id = m.region_id '
    '$clause ORDER BY $order, r.position ASC, m.name ASC, t.id ASC',
    args,
  );
  final byWord = <Object?, List<Map<String, dynamic>>>{};
  for (final row in rows) {
    (byWord[row['id']] ??= []).add(row);
  }
  return byWord.values.map(WordModel.fromRows).toList();
}
