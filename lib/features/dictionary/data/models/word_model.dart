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
    super.communityId,
    super.communityName,
    super.audioAsset,
    super.isReviewed,
    required this.createdAt,
  });

  /// Lee una fila de wordSelect, que reúne palabra, significado y comunidad.
  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'] as String,
      wordPur: map['word_pur'] as String,
      wordEs: map['word_es'] as String,
      phonetic: map['phonetic'] as String?,
      categoryId: map['category_id'] as String,
      conceptId: map['concept_id'] as String,
      communityId: map['community_id'] as String?,
      communityName: map['community_name'] as String?,
      audioAsset: map['audio_asset'] as String?,
      isReviewed: map['review_status'] == 'revisada',
      // La columna se llama create_at desde la versión 1 de la base.
      createdAt: DateTime.parse(map['create_at'] as String),
    );
  }
}
