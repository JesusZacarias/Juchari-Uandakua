import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/features/favorites/presentation/favorites_controller.dart';
import 'package:juchari_uandakua/features/favorites/domain/favorites_actions.dart';
import '../../support/fake_repositories.dart';

void main() {
  test('rechaza identificadores vacíos antes de persistir', () {
    expect(
      () => FavoritesActions(FakeFavoritesRepository()).set(' ', true),
      throwsArgumentError,
    );
  });
  test(
    'un fallo inicial permite reintentar y recuperar los favoritos',
    () async {
      final repo = FakeFavoritesRepository()..fail = true;
      final controller = FavoritesController(FavoritesActions(repo));
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.state.initialized, isFalse);
      repo.fail = false;
      repo.ids.add('one');
      await controller.load();
      expect(controller.state.error, isNull);
      expect(controller.state.ids, contains('one'));
    },
  );
  test('guardar y quitar actualiza la lista compartida', () async {
    final repo = FakeFavoritesRepository();
    final controller = FavoritesController(FavoritesActions(repo));
    addTearDown(controller.dispose);
    await controller.load();
    expect(controller.state.words, isEmpty);
    expect(await controller.toggle(sampleWords.first), isTrue);
    expect(controller.state.ids, contains('one'));
    await controller.toggle(sampleWords.first);
    expect(controller.state.ids, isEmpty);
  });
  test('un fallo al quitar no muestra falsamente que se eliminó', () async {
    final repo = FakeFavoritesRepository()..ids.add('one');
    final controller = FavoritesController(FavoritesActions(repo));
    addTearDown(controller.dispose);
    await controller.load();
    repo.fail = true;
    expect(await controller.toggle(sampleWords.first), isFalse);
    expect(controller.state.ids, contains('one'));
    expect(controller.state.error, isNotNull);
  });
}
