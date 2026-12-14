import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:juchari_uandakua/main.dart' as app;

// Ejecutar en dos procesos: primero guardar, detener la app con adb y luego
// ejecutar con --dart-define=VERIFY_PERSISTENCE=true sin borrar sus datos.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const verify = bool.fromEnvironment('VERIFY_PERSISTENCE');
  testWidgets(
    verify ? 'favorito tras reiniciar Android' : 'guardar favorito en Android',
    (tester) async {
      app.main();
      await tester.pumpAndSettle();
      if (!verify) {
        await tester.enterText(find.byKey(const Key('home-search')), 'ajo');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await tester.tap(find.text('ajusï'));
        await tester.pumpAndSettle();
        if (find.text('Guardar en favoritos').evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('detail-favorite')));
          await tester.pumpAndSettle();
        }
      }
      await tester.tap(find.byKey(const Key('nav-favorites')));
      await tester.pumpAndSettle();
      expect(find.text('ajusï'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
