import 'package:juchari_uandakua/features/credits/presentation/credits_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/presentation/page_frame.dart';
import 'package:juchari_uandakua/core/routes/app_routers.dart';
import 'package:juchari_uandakua/core/theme/app_theme.dart';
import 'package:juchari_uandakua/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:juchari_uandakua/features/favorites/presentation/favorites_providers.dart';
import 'package:juchari_uandakua/features/map/presentation/map_providers.dart';
import '../support/fake_map_repository.dart';
import '../support/fake_repositories.dart';

void main() {
  testWidgets(
    'categorías navega al filtro correcto y créditos muestra autoría',
    (tester) async {
      final router = createAppRouter(initialLocation: '/categories');
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dictionaryRepositoryProvider.overrideWithValue(
              FakeDictionaryRepository(),
            ),
            favoritesRepositoryProvider.overrideWithValue(
              FakeFavoritesRepository(),
            ),
            creditsRepositoryProvider.overrideWithValue(
              FakeCreditsRepository(),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vida cotidiana'));
      await tester.pumpAndSettle();
      expect(find.text('ambokuta'), findsOneWidget);
      expect(find.text('ajusï'), findsNothing);
      await tester.tap(find.byKey(const Key('nav-credits')));
      await tester.pumpAndSettle();
      expect(find.text('Maxwell Lathrop'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final route in [
    '/dictionary',
    '/categories',
    '/dictionary/one',
    '/favorites',
    '/credits',
    '/map',
    '/map?concept=concept-one',
  ]) {
    testWidgets('$route admite texto grande en 320 px', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = createAppRouter(initialLocation: route);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mapRepositoryProvider.overrideWithValue(FakeMapRepository()),
            dictionaryRepositoryProvider.overrideWithValue(
              FakeDictionaryRepository(),
            ),
            favoritesRepositoryProvider.overrideWithValue(
              FakeFavoritesRepository(),
            ),
            creditsRepositoryProvider.overrideWithValue(
              FakeCreditsRepository(),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Inicio → búsqueda → detalle → guardar → Favoritos → quitar', (
    tester,
  ) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creditsRepositoryProvider.overrideWithValue(FakeCreditsRepository()),
          dictionaryRepositoryProvider.overrideWithValue(
            FakeDictionaryRepository(),
          ),
          favoritesRepositoryProvider.overrideWithValue(
            FakeFavoritesRepository(),
          ),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Juchári Uandákua'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('home-search')), 'ajo');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('ajusï'), findsOneWidget);
    expect(find.text('ambokuta'), findsNothing);
    await tester.tap(find.text('ajusï'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detail-favorite')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-favorites')));
    await tester.pumpAndSettle();
    expect(find.text('ajusï'), findsOneWidget);
    await tester.tap(find.byKey(const Key('favorite-one')));
    await tester.pumpAndSettle();
    expect(find.text('Tus palabras, siempre contigo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'el diccionario distingue error, reintento y ausencia de resultados',
    (tester) async {
      final repository = FakeDictionaryRepository()..fail = true;
      final router = createAppRouter(initialLocation: '/dictionary');
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            creditsRepositoryProvider.overrideWithValue(
              FakeCreditsRepository(),
            ),
            dictionaryRepositoryProvider.overrideWithValue(repository),
            favoritesRepositoryProvider.overrideWithValue(
              FakeFavoritesRepository(),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      repository.fail = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('dictionary-search')),
        'sin coincidencia',
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('No encontramos esa palabra'), findsOneWidget);
    },
  );
  testWidgets('la pantalla anterior no se ve detrás de la nueva', (
    tester,
  ) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creditsRepositoryProvider.overrideWithValue(FakeCreditsRepository()),
          dictionaryRepositoryProvider.overrideWithValue(
            FakeDictionaryRepository(),
          ),
          favoritesRepositoryProvider.overrideWithValue(
            FakeFavoritesRepository(),
          ),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    // Secciones: la anterior desaparece sin esperar una animación.
    await tester.tap(find.byKey(const Key('nav-dictionary')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byKey(const Key('home-search')), findsNothing);
    await tester.pumpAndSettle();
    // Detalle: a media transición cada pantalla conserva su fondo opaco.
    await tester.tap(find.text('ajusï'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final frames = find.byType(PageFrame);
    expect(frames, findsNWidgets(2));
    for (final frame in frames.evaluate()) {
      final fill = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byWidget(frame.widget),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(fill.color.a, 1);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail-favorite')), findsOneWidget);
  });
  testWidgets('detalle inexistente ofrece una salida al diccionario', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/dictionary/missing');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creditsRepositoryProvider.overrideWithValue(FakeCreditsRepository()),
          dictionaryRepositoryProvider.overrideWithValue(
            FakeDictionaryRepository(),
          ),
          favoritesRepositoryProvider.overrideWithValue(
            FakeFavoritesRepository(),
          ),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Palabra no encontrada'), findsOneWidget);
    await tester.tap(find.text('Volver al diccionario'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dictionary-search')), findsOneWidget);
  });
  testWidgets(
    'Inicio permite fuente grande en pantalla pequeña sin desbordar',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = createAppRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            creditsRepositoryProvider.overrideWithValue(
              FakeCreditsRepository(),
            ),
            dictionaryRepositoryProvider.overrideWithValue(
              FakeDictionaryRepository(),
            ),
            favoritesRepositoryProvider.overrideWithValue(
              FakeFavoritesRepository(),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
