# Incremento 002 — Vistas y recorridos del MVP

## Resultado y validación
flutter analyze: sin problemas. flutter test: 37 pruebas aprobadas. Android: APK debug generado; recorrido del MVP y persistencia entre dos procesos aprobados en Pixel 6 emulado (Skia).
Pruebas primero: primera ejecución roja por APIs y vistas aún no existentes;
después implementación por capas y verificación. El esquema SQLite permanece v1.

## Clases principales y orden de estudio
1. DictionaryRepository y FavoritesRepository: contratos de consulta y favoritos.
2. DictionaryLocalDataSourceImpl y FavoritesLocalDataSource: operaciones de SQLite.
3. SearchWordsUseCase, GetWordDetailUseCase y FavoritesActions: operaciones de app.
4. DictionaryController: solicitudes y estados; FavoritesController: cambios confirmados.
5. Los providers: ciclo de vida y sustitución de contratos en pruebas.
6. AppTheme, AppSurface, StatusPanel y AppShell: diseño compartido y navegación.
7. HomeScreen, DictionaryScreen, CategoriesScreen, WordDetailScreen,
   FavoritesScreen y CreditsScreen: recorridos de usuario.
8. test/features y integration_test/mvp_flow_test.dart: conductas y evidencia.

## Decisiones
Home reutiliza los antiguos componentes Placeholder completando su propósito.
No se eliminó comportamiento funcional. Aprender y Progreso son futuros.
Favoritos reutiliza Word y persiste sin alterar el catálogo. Créditos consume
metadatos documentados sin inventar autores ni colaboradores.
Android se actualizó a las versiones de las plantillas del Flutter instalado;
se conservó la identidad del paquete y no se tocó SurtiDespensa.

## Inventario acumulado de archivos respecto a Git
Incluye los archivos del incremento 001 que aún no tenían commit y los cambios
de este incremento. Los registrantes de plugins son generados por Flutter.
```text
 M .gitignore
 M README.md
 M analysis_options.yaml
 M android/app/build.gradle.kts
 M android/app/src/main/AndroidManifest.xml
 M android/build.gradle.kts
 M android/gradle.properties
 M android/gradle/wrapper/gradle-wrapper.properties
 M android/settings.gradle.kts
 M lib/core/const/app_colors.dart
 M lib/core/database/app_database.dart
 M lib/core/di/injection_container.dart
 M lib/core/routes/app_routers.dart
 M lib/features/dictionary/data/data_sources/dictionary_local_data_source.dart
 M lib/features/dictionary/data/data_sources/dictionary_local_data_source_impl.dart
 M lib/features/dictionary/data/models/word_model.dart
 M lib/features/dictionary/data/respositories/dictionary_repository_impl.dart
 M lib/features/dictionary/domain/repositories/dictionary_repository.dart
 M lib/features/dictionary/domain/use_cases/search_words_use_case.dart
 M lib/features/dictionary/presentation/controller/dictionary_controller.dart
 M lib/features/dictionary/presentation/controller/states/dictionary_state.dart
 M lib/features/dictionary/presentation/providers/dictionary_providers.dart
 M lib/features/dictionary/presentation/screens/dictionary_screen.dart
 M lib/features/dictionary/presentation/screens/word_detail_screen.dart
 M lib/features/home/presentation/screens/home_screen.dart
 M lib/features/home/presentation/widgets/background.dart
 M lib/features/home/presentation/widgets/custom_navigator_bar.dart
 M lib/features/home/presentation/widgets/custom_navigator_item.dart
 M lib/features/home/presentation/widgets/dashboard.dart
 M lib/features/home/presentation/widgets/dashboard_item.dart
 M lib/features/home/presentation/widgets/header.dart
 M lib/features/home/presentation/widgets/learned_words_counter.dart
 M lib/features/home/presentation/widgets/word_search.dart
 M lib/main.dart
 M linux/flutter/generated_plugin_registrant.cc
 M linux/flutter/generated_plugin_registrant.h
 M linux/flutter/generated_plugins.cmake
 M macos/Flutter/GeneratedPluginRegistrant.swift
 M pubspec.lock
 M pubspec.yaml
 M windows/flutter/generated_plugin_registrant.cc
 M windows/flutter/generated_plugin_registrant.h
 M windows/flutter/generated_plugins.cmake
?? AGENTS.md
?? assets/content/dictionary_v1.json
?? docs/agent-context/01_PRODUCT_SCOPE.md
?? docs/agent-context/02_BUSINESS_RULES.md
?? docs/agent-context/03_ARCHITECTURE.md
?? docs/agent-context/04_DATA_AND_PERSISTENCE.md
?? docs/agent-context/05_DECISIONS_AND_GLOSSARY.md
?? docs/agent-context/06_CURRENT_STATUS.md
?? docs/agent-context/07_PENDING_FEATURES.md
?? docs/agent-context/08_ROADMAP.md
?? docs/agent-context/09_AGENT_CONVENTIONS.md
?? docs/agent-context/README.md
?? docs/changes/001-foundation.md
?? docs/content/README.md
?? docs/content/words-template.csv
?? docs/evidence/mvp/01-home.png
?? docs/evidence/mvp/02-dictionary-search.png
?? docs/evidence/mvp/03-word-detail.png
?? docs/evidence/mvp/04-favorites.png
?? docs/evidence/mvp/05-dictionary.png
?? docs/evidence/mvp/06-categories.png
?? docs/evidence/mvp/07-credits.png
?? docs/evidence/mvp/08-favorites-empty.png
?? docs/manuals/manual-desarrollo.html
?? integration_test/mvp_flow_test.dart
?? integration_test/persistence_test.dart
?? lib/core/database/seed_catalog.dart
?? lib/core/database/seed_importer.dart
?? lib/core/presentation/app_shell.dart
?? lib/core/presentation/app_surface.dart
?? lib/core/presentation/page_heading.dart
?? lib/core/presentation/status_panel.dart
?? lib/core/theme/app_theme.dart
?? lib/features/credits/data/asset_credits_repository.dart
?? lib/features/credits/domain/content_credits.dart
?? lib/features/credits/presentation/credits_providers.dart
?? lib/features/credits/presentation/credits_screen.dart
?? lib/features/dictionary/domain/entities/word_detail.dart
?? lib/features/dictionary/domain/use_cases/get_categories_use_case.dart
?? lib/features/dictionary/domain/use_cases/get_word_detail_use_case.dart
?? lib/features/dictionary/presentation/screens/categories_screen.dart
?? lib/features/dictionary/presentation/widgets/word_card.dart
?? lib/features/favorites/data/favorites_local_data_source.dart
?? lib/features/favorites/data/sqlite_favorites_repository.dart
?? lib/features/favorites/domain/favorites_actions.dart
?? lib/features/favorites/domain/favorites_repository.dart
?? lib/features/favorites/presentation/favorites_controller.dart
?? lib/features/favorites/presentation/favorites_providers.dart
?? lib/features/favorites/presentation/favorites_screen.dart
?? test/app_bootstrap_test.dart
?? test/core/database/database_persistence_test.dart
?? test/core/database/seed_catalog_test.dart
?? test/features/credits/credits_repository_test.dart
?? test/features/dictionary/data/word_model_test.dart
?? test/features/dictionary/domain/word_detail_test.dart
?? test/features/dictionary/presentation/dictionary_controller_test.dart
?? test/features/favorites/favorites_controller_test.dart
?? test/features/favorites/favorites_repository_test.dart
?? test/features/mvp_navigation_test.dart
?? test/support/fake_repositories.dart
?? test_driver/integration_test.dart
?? test_driver/persistence_test.dart

```

## Límites
Contenido pendiente de revisión comunitaria y ampliación. Emblema definitivo
pendiente. La importación de CSV externa, lecciones, audio y cuentas quedan
fuera de estas vistas. Ver 06_CURRENT_STATUS.md para resultado Android concreto.
