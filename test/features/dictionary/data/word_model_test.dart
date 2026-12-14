import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/features/dictionary/data/models/word_model.dart';

void main() {
  test('conserva ambos idiomas y fecha UTC al pasar por SQLite', () {
    final word = WordModel(
      id: 'test',
      wordPur: 'ajusï',
      wordEs: 'ajo',
      categoryId: 'category',
      createdAt: DateTime.parse('2026-10-18T18:00:00-06:00'),
    );
    final row = word.toMap();
    expect(row['word_es'], 'ajo');
    expect(row, contains('create_at'));
    expect(row, isNot(contains('created_at')));
    expect(row['create_at'], '2026-10-19T00:00:00.000Z');
    final restored = WordModel.fromMap(row);
    expect(restored.wordPur, word.wordPur);
    expect(restored.wordEs, word.wordEs);
    expect(restored.phonetic, isNull);
    expect(restored.createdAt.isAtSameMomentAs(word.createdAt), isTrue);
  });
}
