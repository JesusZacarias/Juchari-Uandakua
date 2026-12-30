import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/routes/app_routers.dart';
import 'package:juchari_uandakua/core/theme/app_theme.dart';
import 'package:juchari_uandakua/features/credits/presentation/credits_providers.dart';
import 'package:juchari_uandakua/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:juchari_uandakua/features/favorites/presentation/favorites_providers.dart';
import 'package:juchari_uandakua/features/map/domain/map_outline.dart';
import 'package:juchari_uandakua/features/map/presentation/community_map.dart';
import 'package:juchari_uandakua/features/map/presentation/map_providers.dart';
import '../../support/fake_map_repository.dart';
import '../../support/fake_repositories.dart';

Future<void> open(
  WidgetTester tester,
  FakeMapRepository repository,
  String location,
) async {
  final router = createAppRouter(initialLocation: location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        mapRepositoryProvider.overrideWithValue(repository),
        dictionaryRepositoryProvider.overrideWithValue(
          FakeDictionaryRepository(),
        ),
        favoritesRepositoryProvider.overrideWithValue(
          FakeFavoritesRepository(),
        ),
        creditsRepositoryProvider.overrideWithValue(FakeCreditsRepository()),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('la proyección coloca las esquinas y el norte arriba', () {
    const outline = MapOutline(
      west: -103,
      south: 19,
      east: -101,
      north: 20,
      source: '',
      municipalities: [],
    );
    const project = MapProjection(outline, Size(200, 100));
    expect(project(-103, 20), Offset.zero);
    expect(project(-101, 19), const Offset(200, 100));
    expect(project(-102, 19.5), const Offset(100, 50));
  });

  testWidgets('se elige la región desde el mapa o desde la lista', (
    tester,
  ) async {
    await open(tester, FakeMapRepository(), '/map');
    // Abre en la región que ya tiene palabras y nombra el pueblo.
    expect(find.text('Pueblos participantes: Pueblo A'), findsOneWidget);
    expect(find.text('texto A'), findsOneWidget);
    expect(find.text('Región A · Pueblo A'), findsOneWidget);
    await tester.tap(find.byKey(const Key('community-160020001')));
    await tester.pumpAndSettle();
    expect(find.text('texto A'), findsNothing);
    expect(
      find.text('Aún no tenemos palabras de esta región.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('region-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('region-a')));
    await tester.pumpAndSettle();
    expect(find.text('texto A'), findsOneWidget);
  });

  testWidgets('del detalle se llega al mapa de ese significado', (
    tester,
  ) async {
    await open(tester, FakeMapRepository(), '/dictionary/two');
    await tester.ensureVisible(find.byKey(const Key('detail-map')));
    await tester.tap(find.byKey(const Key('detail-map')));
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo se dice «significado de prueba»?'), findsOneWidget);
    // La palabra registrada es de otro significado: ninguna región la tiene.
    expect(
      find.text('Aún no sabemos cómo se dice en esta región.'),
      findsOneWidget,
    );
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volver'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail-map')), findsOneWidget);
  });

  testWidgets('un error permite reintentar', (tester) async {
    final repository = FakeMapRepository()..fail = true;
    await open(tester, repository, '/map');
    expect(find.text('No pudimos cargar el mapa'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('community-160010001')), findsOneWidget);
  });
}
