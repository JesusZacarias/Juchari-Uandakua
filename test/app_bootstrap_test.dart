import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juchari_uandakua/main.dart';

void main() {
  testWidgets('muestra carga, informa el fallo y permite reintentar', (
    tester,
  ) async {
    final firstAttempt = Completer<void>();
    var attempts = 0;
    await tester.pumpWidget(
      AppBootstrap(
        initialize: () {
          attempts++;
          if (attempts == 1) return firstAttempt.future;
          return Future<void>.error(StateError('Fallo local de prueba'));
        },
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    firstAttempt.completeError(StateError('Fallo local de prueba'));
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos preparar el diccionario local.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
