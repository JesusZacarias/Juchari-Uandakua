import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:juchari_uandakua/main.dart' as app;

/// Reproduce la primera voz del catálogo con el reproductor real del teléfono.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Finder icon(IconData data) => find.byIcon(data);
  Future<bool> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return finder.evaluate().isNotEmpty;
  }

  testWidgets('una voz suena y termina sola', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: app.AppBootstrap()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-dictionary')));
    await tester.pumpAndSettle();
    final play = icon(Icons.volume_up_rounded);
    for (var i = 0; i < 40 && play.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    if (play.evaluate().isEmpty) {
      markTestSkipped('El catálogo todavía no tiene voces.');
      return;
    }
    await tester.ensureVisible(play.first);
    await tester.pumpAndSettle();
    await tester.tap(play.first);
    await tester.pump();
    expect(icon(Icons.stop_rounded), findsOneWidget);
    // Vuelve a "Escuchar" solo cuando el teléfono avisa que terminó.
    for (
      var i = 0;
      i < 100 && icon(Icons.stop_rounded).evaluate().isNotEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(icon(Icons.stop_rounded), findsNothing);
    expect(await waitFor(tester, play), isTrue);
    expect(find.text('No pudimos reproducir esta voz.'), findsNothing);
  });
}
