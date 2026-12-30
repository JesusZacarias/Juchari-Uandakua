import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/features/credits/data/asset_credits_repository.dart';

class TestBundle extends CachingAssetBundle {
  final bool fail;
  TestBundle({this.fail = false});
  @override
  Future<ByteData> load(String key) async => throw UnimplementedError();
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (fail) throw StateError('Fuente no disponible');
    return File(key).readAsString();
  }
}

void main() {
  test('cada entrada del lote tiene autor y página de procedencia', () async {
    final credits = await AssetCreditsRepository(TestBundle()).load();
    expect(
      credits.sources.map((source) => source.author),
      containsAll(['Maxwell Lathrop', 'INEGI']),
    );
    expect(credits.references, hasLength(10));
    expect(credits.references['lathrop-2007-002']!.single.page, 1);
    expect(credits.references['lathrop-2007-010']!.single.page, 2);
  });
  test(
    'propaga fallo de lectura para que la vista ofrezca reintento',
    () async {
      await expectLater(
        AssetCreditsRepository(TestBundle(fail: true)).load(),
        throwsStateError,
      );
    },
  );
}
