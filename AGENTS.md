# Juchári Uandákua — instrucciones para agentes

## Lectura previa
Si piden retomar el proyecto, empieza por docs/RETOMAR.md y mantenlo al día.
Lee docs/agent-context/README.md y todos sus documentos en orden. El chat del
producto y este repositorio son las fuentes de verdad. Informa discrepancias.

## Producto y colaboración
Diccionario bilingüe educativo P’urhépecha/español, offline-first, sin cuenta.
Definición y prioridades vigentes: docs/PROPUESTA_PROYECTO.md.
Trabaja por incrementos pequeños: explica propósito, reglas, implementación,
pruebas y límites. Comunica en español; usa nombres técnicos en inglés y
comentarios útiles en español. Después de cada avance indica archivos y orden
de estudio. No declares una función terminada sin evidencia de ejecución.

## Arquitectura
Feature-first con Domain, Data y Presentation. Conserva Riverpod con
StateNotifier (legacy), GetIt, GoRouter y SQLite/sqflite. Domain no importa
Flutter, Data ni SQLite. Widgets no consultan la base directamente. Reutiliza
Word en Favoritos. No crees capas sin una responsabilidad real.

## Reglas y límites
No inventes traducciones, pronunciación, región, autores ni estadísticas.
Conserva fuentes y grafía original; la revisión comunitaria sigue pendiente.
No reemplaces el stack, cambies el alcance ni modifiques el esquema sin
explicar impacto y obtener aprobación. No borres datos ni cambios ajenos.
Publicar, firmar para distribución, enviar mensajes externos, incorporar
servicios de pago o publicar datos personales requieren autorización.
Los colaboradores se acreditan con su consentimiento.
SurtiDespensa es referencia metodológica de solo lectura: no modificarlo ni
trasladar su dominio, backend o reglas. No agregar dependencias sin necesidad.

## Verificación
Desde la raíz, en PowerShell:
```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```
Las pruebas SQLite en escritorio usan sqflite_common_ffi como dependencia de
desarrollo. Verifica también en Android los flujos críticos y la persistencia
tras cerrar y reabrir completamente. Diferencia pruebas de widgets de revisión
visual en dispositivo. Actualiza estado y manual con resultados reales.

## Recorrido móvil y evidencia
```powershell
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/mvp_flow_test.dart -d emulator-5554
```
El identificador del dispositivo debe obtenerse con flutter devices. El driver
guarda imágenes en docs/evidence/mvp. Revisa visualmente las capturas. Nunca
confundas un APK de integration_test con el APK normal para el usuario: al
terminar genera flutter build apk --debug con lib/main.dart como entrada.

La prueba de persistencia móvil se ejecuta en dos procesos sin borrar datos:
```powershell
flutter drive --keep-app-running --driver=test_driver/persistence_test.dart --target=integration_test/persistence_test.dart -d emulator-5554
adb -s emulator-5554 shell am force-stop com.example.juchari_uandakua
flutter drive --keep-app-running --driver=test_driver/persistence_test.dart --target=integration_test/persistence_test.dart --dart-define=VERIFY_PERSISTENCE=true -d emulator-5554
```
El primer proceso guarda ajo; el segundo solo consulta y verifica el favorito.
--keep-app-running es indispensable: por defecto drive desinstala al terminar.
No usar flutter clean ni borrar datos entre ambos. Consulta el estado actual
para distinguir pruebas escritas de pruebas ejecutadas con éxito.
