import 'package:juchari_uandakua/core/database/seed_catalog.dart';
import 'package:juchari_uandakua/features/dictionary/data/models/word_model.dart';
import 'package:sqflite/sqflite.dart';

/// Reaplicar el mismo lote no duplica filas ni modifica favoritos.
Future<void> importSeedCatalog(Database database, SeedCatalog catalog) async {
  await database.transaction((transaction) async {
    for (final category in catalog.categories) {
      await _upsert(transaction, 'categories', {
        for (final key in ['id', 'name_es', 'name_pur', 'description'])
          key: category[key],
      });
    }
    for (final word in catalog.words) {
      await _upsert(transaction, 'words', WordModel.fromMap(word).toMap());
    }
    for (final example in catalog.examples) {
      await _upsert(transaction, 'examples', {
        for (final key in ['id', 'word_id', 'example_pur', 'example_es'])
          key: example[key],
      });
    }
  });
}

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
