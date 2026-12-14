# Evidencia del MVP

- flutter analyze: sin problemas.
- flutter test: 37 aprobadas después de las correcciones visuales.
- Integración Android: recorrido completo aprobado; guardar y recuperar después
  de detener el proceso aprobado en dos ejecuciones independientes.
- Compilación final: flutter build apk --debug --target lib/main.dart.

## Verificación Android y revisión visual
Se ejecutaron tres casos Android: guardar un favorito, consultarlo desde otro
proceso después de adb am force-stop y recorrer las seis vistas incluyendo
eliminación y estado vacío. Todos aprobaron. Las 37 pruebas de flutter test
también se repitieron después de corregir el recorte visual de las tarjetas.

Entorno: Pixel 6 emulado, imagen de sistema API 37.2, pantalla 720x1600/densidad
280. Los comandos de integración usaron --no-enable-impeller y
--keep-app-running. El renderer predeterminado cerró el emulador; Skia permitió
completar las pruebas. Queda pendiente comprobar dispositivos físicos con el
renderer predeterminado. No se alteró el renderer de producción en el manifiesto.

Ocho capturas revisadas en docs/evidence/mvp: contenido del árbol Flutter
mediante RenderRepaintBoundary en el Android real emulado. No incluyen barras
del sistema ni constituyen goldens. La captura nativa SurfaceView se bloqueaba.
La revisión detectó letras recortadas por el Material interior de AppSurface;
se movió el padding dentro del área recortada y se repitieron prueba y capturas.

El manual HTML incorpora las capturas y sus enlaces locales están verificados.
No se confirmó su renderizado en navegador: la herramienta bloqueó el protocolo
file:// por su política. No se intentó evadir esa restricción.

APK normal: build\app\outputs\flutter-apk\app-debug.apk
Tamaño: 180073626 bytes
SHA-256: d13c647a900030c4d98eddfcc9f611e045c66e4524b4cc02ec5513726b2f8782

juchari-unit-final.log:
```text
00:08 +37: All tests passed!
```

juchari-persistence-prepare.log:
```text
I/flutter ( 6527): 00:10 +2: All tests passed!
All tests passed.
```

juchari-persistence-verify.log:
```text
I/flutter ( 7139): 00:06 +2: All tests passed!
All tests passed.
```

juchari-integration.log:
```text
I/flutter (10415): 00:16 +2: All tests passed!
All tests passed.
```
