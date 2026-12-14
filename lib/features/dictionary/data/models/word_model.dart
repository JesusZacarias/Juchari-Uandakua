import 'package:juchari_uandakua/features/dictionary/domain/entities/word.dart';

class WordModel extends Word {
  final DateTime createdAt;

  WordModel({
    required super.id,
    required super.wordPur,
    required super.wordEs,
    super.phonetic,
    required super.categoryId,
    required this.createdAt,
  });

  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'] as String,
      wordPur: map['word_pur'] as String,
      wordEs: map['word_es'] as String,
      phonetic: map['phonetic'] as String?,
      categoryId: map['category_id'] as String,
      // El esquema existente usa create_at; corregimos el modelo, no la tabla.
      createdAt: DateTime.parse(map['create_at'] as String),
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'word_pur': wordPur,
    'word_es': wordEs,
    'phonetic': phonetic,
    'category_id': categoryId,
    'create_at': createdAt.toUtc().toIso8601String(),
  };
}
