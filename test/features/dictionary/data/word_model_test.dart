import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/features/dictionary/data/models/word_model.dart';

void main() {
  test('lee la grafía, el significado y una comunidad desconocida', () {
    final word = WordModel.fromMap({
      'id': 'test',
      'word_pur': 'ajusï',
      'word_es': 'ajo',
      'category_id': 'category',
      'concept_id': 'concept',
      'create_at': '2026-10-19T00:00:00.000Z',
    });
    expect(word.wordPur, 'ajusï');
    expect(word.wordEs, 'ajo');
    expect(word.conceptId, 'concept');
    expect(word.phonetic, isNull);
    expect(word.communityId, isNull);
    expect(word.createdAt.isUtc, isTrue);
  });
}
