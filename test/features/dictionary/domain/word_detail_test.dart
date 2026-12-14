import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/features/dictionary/domain/entities/example.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/get_word_detail_use_case.dart';
import '../../../support/fake_repositories.dart';

class DetailRepository extends FakeDictionaryRepository {
  @override
  Future<List<Example>> getExamples(String id) async => [
    Example(
      id: 'example-test',
      wordId: id,
      examplePur: 'Texto de prueba sin valor lingüístico',
      exampleEs: 'Ejemplo sintético de test',
    ),
  ];
}

void main() {
  test('detalle reúne categoría y ejemplos sin duplicar Word', () async {
    final detail = await GetWordDetailUseCase(DetailRepository())('one');
    expect(detail!.word, same(sampleWords.first));
    expect(detail.category!.nameEs, 'Naturaleza');
    expect(detail.examples.single.wordId, 'one');
  });
  test('detalle inexistente devuelve null', () async {
    expect(await GetWordDetailUseCase(DetailRepository())('missing'), isNull);
  });
}
