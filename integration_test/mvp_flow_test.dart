import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:juchari_uandakua/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final captureKey = GlobalKey();
  Future<void> capture(String name) async {
    // Capturamos el árbol Flutter real. Evita el bloqueo de la conversión de
    // SurfaceView en este emulador; no incluye barras del sistema ni platform views.
    final boundary =
        captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary
        .toImage(pixelRatio: 1.5)
        .timeout(const Duration(seconds: 20));
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    binding.reportData ??= <String, dynamic>{};
    binding.reportData!['screenshots'] ??= <dynamic>[];
    (binding.reportData!['screenshots'] as List<dynamic>).add({
      'screenshotName': name,
      'bytes': data!.buffer.asUint8List().toList(),
    });
  }

  testWidgets('recorrido offline del MVP', (tester) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: captureKey,
        child: const ProviderScope(child: app.AppBootstrap()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Juchári Uandákua'), findsOneWidget);
    await capture('01-home');

    await tester.enterText(find.byKey(const Key('home-search')), 'ajo');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('ajusï'), findsOneWidget);
    await capture('02-dictionary-search');
    await tester.tap(find.text('ajusï'));
    await tester.pumpAndSettle();
    await capture('03-word-detail');
    if (find.text('Guardar en favoritos').evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('detail-favorite')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('nav-favorites')));
    await tester.pumpAndSettle();
    expect(find.text('ajusï'), findsOneWidget);
    await capture('04-favorites');

    await tester.tap(find.byKey(const Key('nav-dictionary')));
    await tester.pumpAndSettle();
    await capture('05-dictionary');
    await tester.tap(find.text('Explorar categorías'));
    await tester.pumpAndSettle();
    expect(find.text('Vida cotidiana'), findsOneWidget);
    await capture('06-categories');
    await tester.tap(find.text('Vida cotidiana'));
    await tester.pumpAndSettle();
    expect(find.text('ambokuta'), findsOneWidget);
    expect(find.text('ajusï'), findsNothing);

    await tester.tap(find.byKey(const Key('nav-credits')));
    await tester.pumpAndSettle();
    expect(find.text('Maxwell Lathrop'), findsOneWidget);
    await capture('07-credits');
    await tester.tap(find.byKey(const Key('nav-favorites')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('favorite-lathrop-2007-002')));
    await tester.pumpAndSettle();
    expect(find.text('Tus palabras, siempre contigo'), findsOneWidget);
    await capture('08-favorites-empty');

    await tester.tap(find.byKey(const Key('nav-home')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mapa de voces'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mapa de voces'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('community-160650006')), findsOneWidget);
    expect(find.byKey(const Key('community-160240004')), findsOneWidget);
    expect(find.text('Sierra o Meseta'), findsWidgets);
    await capture('09-map');
    expect(tester.takeException(), isNull);
  });
}
