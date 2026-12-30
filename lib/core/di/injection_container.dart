import 'package:flutter/services.dart';
import '../../features/favorites/domain/favorites_repository.dart';
import '../../features/favorites/domain/favorites_actions.dart';
import '../../features/favorites/data/sqlite_favorites_repository.dart';
import '../../features/audio/data/asset_pronunciation_player.dart';
import '../../features/audio/domain/pronunciation_player.dart';
import '../../features/map/data/map_repository_impl.dart';
import '../../features/map/domain/map_repository.dart';
import '../../features/credits/domain/content_credits.dart';
import '../../features/credits/data/asset_credits_repository.dart';
import '../../features/dictionary/domain/use_cases/get_categories_use_case.dart';
import '../../features/dictionary/domain/use_cases/get_word_detail_use_case.dart';
import 'package:get_it/get_it.dart';
import 'package:juchari_uandakua/features/dictionary/data/data_sources/dictionary_local_data_source.dart';
import 'package:juchari_uandakua/features/dictionary/data/data_sources/dictionary_local_data_source_impl.dart';
import 'package:juchari_uandakua/features/dictionary/data/respositories/dictionary_repository_impl.dart';
import 'package:juchari_uandakua/features/dictionary/domain/repositories/dictionary_repository.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/get_all_words_use_case.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/get_word_by_id_use_case.dart';
import 'package:juchari_uandakua/features/dictionary/domain/use_cases/search_words_use_case.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:juchari_uandakua/core/database/app_database.dart';

// Toda la app usara una sola instancia
/*
Regla importante

Siempre registra de abajo hacia , es decir:

Infraestructura

Data

Domain

Presentation

*Nunca registrar algo que aún no existe
 */

final sl = GetIt.instance;
// sl = Service locator
// Punto único de inicializacion de dependencias

Future<void> configureDependencies() async {
  if (sl.isRegistered<Database>()) return;
  // Registramos base de datos
  final database = await initDatabase();
  sl.registerLazySingleton<Database>(() => database);
  // Registramos DataSource
  sl.registerLazySingleton<DictionaryLocalDataSource>(
    () => DictionaryLocalDataSourceImpl(sl()),
  );
  // registramos Repositorio de Diccionario
  sl.registerLazySingleton<DictionaryRepository>(
    () => DictionaryRepositoryImpl(sl()),
  );
  // registramos UseCases
  sl.registerLazySingleton(() => GetAllWordsUseCase(sl()));
  sl.registerLazySingleton(() => GetWordByIdUseCase(sl()));
  sl.registerLazySingleton(() => SearchWordsUseCase(sl()));
  sl.registerLazySingleton(() => GetCategoriesUseCase(sl()));
  sl.registerLazySingleton(() => GetWordDetailUseCase(sl()));
  sl.registerLazySingleton<FavoritesRepository>(
    () => SqliteFavoritesRepository(sl()),
  );
  sl.registerLazySingleton(() => FavoritesActions(sl()));
  sl.registerLazySingleton<MapRepository>(
    () => MapRepositoryImpl(sl(), rootBundle),
  );
  sl.registerLazySingleton<PronunciationPlayer>(AssetPronunciationPlayer.new);
  sl.registerLazySingleton<CreditsRepository>(
    () => AssetCreditsRepository(rootBundle),
  );
}
