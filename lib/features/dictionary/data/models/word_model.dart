import 'package:juchari_uandakua/features/dictionary/domain/entities/word.dart';

class WordModel extends Word {
  final DateTime createdAt;

  WordModel({
    required super.id,
    required super.wordPur,
    required super.wordEs,
    super.phonetic,
    required super.categoryId,
    required super.conceptId,
    super.origin,
    super.testimonies,
    required this.createdAt,
  });

  /// Reúne las filas de una misma palabra: hay una por testimonio.
  factory WordModel.fromRows(List<Map<String, dynamic>> rows) {
    final map = rows.first;
    return WordModel(
      id: map['id'] as String,
      wordPur: map['word_pur'] as String,
      wordEs: map['word_es'] as String,
      phonetic: map['phonetic'] as String?,
      categoryId: map['category_id'] as String,
      conceptId: map['concept_id'] as String,
      origin: switch (map['origin']) {
        'purepecha' => WordOrigin.purepecha,
        'prestamo' => WordOrigin.loan,
        _ => null,
      },
      testimonies: [
        for (final row in rows)
          if (row['testimony_id'] != null)
            Testimony(
              communityId: row['community_id'] as String?,
              communityName: row['community_name'] as String?,
              regionId: row['region_id'] as String?,
              regionName: row['region_name'] as String?,
              audioAsset: row['audio_asset'] as String?,
              isReviewed: row['review_status'] == 'revisada',
            ),
      ],
      // La columna se llama create_at desde la versión 1 de la base.
      createdAt: DateTime.parse(map['create_at'] as String),
    );
  }
}
