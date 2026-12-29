import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection_container.dart';
import '../domain/get_voices_map_use_case.dart';
import '../domain/map_repository.dart';

final mapRepositoryProvider = Provider<MapRepository>((ref) => sl());

/// El parámetro es el significado que se compara, o null para todo el acervo.
final voicesMapProvider = FutureProvider.autoDispose.family<VoicesMap, String?>(
  (ref, conceptId) => GetVoicesMapUseCase(ref.watch(mapRepositoryProvider))(
    conceptId: conceptId,
  ),
);
