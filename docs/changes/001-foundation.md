# Incremento 001 — Base local y contenido inicial

## Resultado
Se preservan esquema y stack. Se corrigen mapeo, lectura de ID inexistente e
inicialización; se agrega catálogo documentado y carga transaccional. No se
implementó todavía Home ni el recorrido visual del diccionario.

## Evidencia
dart format aplicado. flutter analyze: sin problemas. flutter test: 11 aprobadas.
APK: intento fallido por descarga de Gradle (DNS) y Java 25/Gradle 8.12.
No hay evidencia de ejecución en Android. Manual inicial sin QA visual aún.

## Orden de estudio
1. ../agent-context/README.md y alcance/reglas.
2. ../../lib/features/dictionary/data/models/word_model.dart: mapeo Dart/SQLite.
3. ../../lib/core/database/seed_catalog.dart: validación del catálogo completo.
4. ../../lib/core/database/seed_importer.dart: transacción y actualización por ID.
5. ../../lib/core/database/app_database.dart: apertura y carga inicial.
6. ../../lib/main.dart: ProviderScope, inicialización y reintento.
7. ../../test/core/database/database_persistence_test.dart y pruebas restantes.
8. ../manuals/manual-desarrollo.html: explicación integrada y próximos pasos.

## Archivos funcionales modificados
- README.md
- pubspec.yaml y pubspec.lock: asset y dependencia de pruebas SQLite.
- lib/main.dart
- lib/core/database/app_database.dart
- lib/features/dictionary/data/models/word_model.dart
- lib/features/dictionary/data/data_sources/dictionary_local_data_source_impl.dart

## Archivos creados
- AGENTS.md
- assets/content/dictionary_v1.json
- lib/core/database/seed_catalog.dart
- lib/core/database/seed_importer.dart
- test/app_bootstrap_test.dart
- test/core/database/seed_catalog_test.dart
- test/core/database/database_persistence_test.dart
- test/features/dictionary/data/word_model_test.dart
- docs/content/README.md
- docs/content/words-template.csv
- docs/manuals/manual-desarrollo.html
- docs/agent-context/README.md
- docs/agent-context/01_PRODUCT_SCOPE.md
- docs/agent-context/02_BUSINESS_RULES.md
- docs/agent-context/03_ARCHITECTURE.md
- docs/agent-context/04_DATA_AND_PERSISTENCE.md
- docs/agent-context/05_DECISIONS_AND_GLOSSARY.md
- docs/agent-context/06_CURRENT_STATUS.md
- docs/agent-context/07_PENDING_FEATURES.md
- docs/agent-context/08_ROADMAP.md
- docs/agent-context/09_AGENT_CONVENTIONS.md
- docs/changes/001-foundation.md (este registro).

## Ajustes incidentales observados
dart format añadió separación de imports en dictionary_controller.dart y una
nueva línea en las pantallas vacías dictionary_screen.dart/word_detail_screen.dart.
Flutter añadió flags de compatibilidad a android/gradle.properties al compilar.
Git también muestra cambios en analysis_options.yaml (exclusiones de carpetas
de plataformas) y en registrantes generados de Linux/macOS/Windows; los
registrantes no presentan diferencias de contenido en git diff --stat.
No se eliminaron cambios ajenos ni se alteró SurtiDespensa.

## Siguiente incremento
Tema, componentes visuales compartidos y Home conectada a GoRouter; después
Dictionary. Créditos y fuentes es parte del MVP, aún pendiente de pantalla.
