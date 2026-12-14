import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/di/injection_container.dart';
import '../domain/favorites_repository.dart';
import '../domain/favorites_actions.dart';
import 'favorites_controller.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => sl(),
);
final favoritesControllerProvider =
    StateNotifierProvider<FavoritesController, FavoritesState>(
      (ref) => FavoritesController(
        FavoritesActions(ref.watch(favoritesRepositoryProvider)),
      )..load(),
    );
