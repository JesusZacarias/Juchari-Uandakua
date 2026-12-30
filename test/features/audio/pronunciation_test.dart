import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/core/routes/app_routers.dart';
import 'package:juchari_uandakua/core/theme/app_theme.dart';
import 'package:juchari_uandakua/features/audio/domain/pronunciation_player.dart';
import 'package:juchari_uandakua/features/audio/presentation/audio_providers.dart';
import 'package:juchari_uandakua/features/audio/presentation/pronunciation_controller.dart';
import 'package:juchari_uandakua/features/credits/presentation/credits_providers.dart';
import 'package:juchari_uandakua/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:juchari_uandakua/features/favorites/presentation/favorites_providers.dart';
import 'package:juchari_uandakua/features/dictionary/domain/entities/word.dart';
import '../../support/fake_repositories.dart';

class FakePlayer implements PronunciationPlayer {
  final completed = StreamController<void>.broadcast(sync: true);
  final calls = <String>[];
  final failing = <String, Completer<void>>{};
  @override
  Stream<void> get onComplete => completed.stream;
  @override
  Future<void> play(String asset) {
    calls.add(asset);
    return failing[asset]?.future ?? Future.value();
  }

  @override
  Future<void> stop() async => calls.add('stop');
}

void main() {
  test('una voz a la vez; termina sola o al tocarla de nuevo', () async {
    final player = FakePlayer();
    final controller = PronunciationController(player);
    addTearDown(controller.dispose);
    await controller.toggle('a');
    await controller.toggle('b');
    expect(controller.state, 'b');
    player.completed.add(null);
    expect(controller.state, isNull);
    await controller.toggle('b');
    await controller.toggle('b');
    expect(controller.state, isNull);
    expect(player.calls, ['a', 'b', 'b', 'stop']);
  });

  test('el fallo tardío de una voz no apaga la siguiente', () async {
    final player = FakePlayer();
    final failure = player.failing['a'] = Completer<void>();
    final controller = PronunciationController(player);
    addTearDown(controller.dispose);
    final first = controller.toggle('a');
    await controller.toggle('b');
    failure.completeError(StateError('Fallo de prueba'));
    await first;
    expect(controller.state, 'b');
  });

  testWidgets('se escucha desde la lista y el detalle, e informa un fallo', (
    tester,
  ) async {
    final player = FakePlayer();
    final router = createAppRouter(initialLocation: '/dictionary');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pronunciationPlayerProvider.overrideWithValue(player),
          dictionaryRepositoryProvider.overrideWithValue(
            FakeDictionaryRepository([
              TestWord(
                'one',
                'texto A',
                'prueba',
                'nature',
                origin: WordOrigin.loan,
                testimonies: const [
                  Testimony(
                    communityId: '1',
                    communityName: 'Pueblo A',
                    regionId: 'r',
                    regionName: 'Región R',
                    audioAsset: 'a',
                    isReviewed: true,
                  ),
                ],
              ),
              TestWord(
                'two',
                'texto B',
                'prueba',
                'nature',
                conceptId: 'concept-one',
              ),
            ]),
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
    expect(find.text('Región R · Voz de Pueblo A'), findsOneWidget);
    // La palabra sin grabación no ofrece un botón que no funcionaría.
    expect(find.byTooltip('Escuchar texto B'), findsNothing);
    await tester.tap(find.byTooltip('Escuchar texto A'));
    await tester.pump();
    expect(find.byTooltip('Detener texto A'), findsOneWidget);
    player.completed.add(null);
    await tester.pump();
    expect(find.byTooltip('Escuchar texto A'), findsOneWidget);

    await tester.tap(find.text('texto A'));
    await tester.pumpAndSettle();
    final failure = player.failing['a'] = Completer<void>();
    await tester.tap(find.text('Escuchar'));
    await tester.pump();
    failure.completeError(StateError('Fallo de prueba'));
    await tester.pumpAndSettle();
    expect(find.text('No pudimos reproducir esta voz.'), findsOneWidget);
    expect(find.text('Escuchar'), findsOneWidget);
    expect(find.text('Palabra adaptada del español.'), findsOneWidget);
    expect(find.text('Voz de Pueblo A · confirmada'), findsOneWidget);
    // La otra forma del mismo significado se ofrece desde el detalle.
    expect(find.text('También se dice'), findsOneWidget);
    expect(find.text('texto B'), findsOneWidget);
  });
}
