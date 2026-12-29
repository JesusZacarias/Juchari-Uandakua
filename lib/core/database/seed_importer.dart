import 'package:juchari_uandakua/core/database/seed_catalog.dart';
import 'package:juchari_uandakua/core/text/search_text.dart';
import 'package:sqflite/sqflite.dart';

/// Reaplicar el mismo lote no duplica filas ni modifica favoritos.
Future<void> importSeedCatalog(Database database, SeedCatalog catalog) async {
  await database.transaction((transaction) async {
    // El orden respeta las claves foráneas.
    for (final community in catalog.communities) {
      await _upsert(
        transaction,
        'communities',
        _pick(community, [
          'id',
          'name',
          'municipality',
          'region',
          'latitude',
          'longitude',
        ]),
      );
    }
    for (final source in catalog.sources) {
      await _upsert(
        transaction,
        'sources',
        _pick(source, [
          'id',
          'type',
          'title',
          'author',
          'publisher',
          'edition',
          'url',
          'rights_status',
        ]),
      );
    }
    for (final category in catalog.categories) {
      await _upsert(
        transaction,
        'categories',
        _pick(category, ['id', 'name_es', 'name_pur', 'description']),
      );
    }
    for (final concept in catalog.concepts) {
      await _upsert(transaction, 'concepts', {
        ..._pick(concept, ['id', 'meaning_es', 'category_id', 'note']),
        'search_es': normalizeForSearch(concept['meaning_es'] as String),
      });
    }
    for (final word in catalog.words) {
      await _upsert(transaction, 'words', {
        ..._pick(word, [
          'id',
          'concept_id',
          'community_id',
          'word_pur',
          'phonetic',
          'audio_asset',
          'source_id',
          'source_page',
          'review_status',
        ]),
        'search_pur': normalizeForSearch(word['word_pur'] as String),
        'create_at': DateTime.parse(
          word['create_at'] as String,
        ).toUtc().toIso8601String(),
      });
    }
    for (final example in catalog.examples) {
      await _upsert(
        transaction,
        'examples',
        _pick(example, ['id', 'word_id', 'example_pur', 'example_es']),
      );
    }
  });
}

Map<String, Object?> _pick(Map<String, dynamic> row, List<String> keys) => {
  for (final key in keys) key: row[key],
};

Future<void> _upsert(
  Transaction transaction,
  String table,
  Map<String, Object?> values,
) async {
  final id = values['id'];
  final existing = await transaction.query(
    table,
    columns: ['id'],
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  );
  if (existing.isEmpty) {
    await transaction.insert(table, values);
  } else {
    // REPLACE elimina y reinserta: UPDATE preserva las referencias existentes.
    final updates = Map<String, Object?>.of(values)..remove('id');
    if (table == 'words') updates.remove('create_at');
    await transaction.update(table, updates, where: 'id = ?', whereArgs: [id]);
  }
}
