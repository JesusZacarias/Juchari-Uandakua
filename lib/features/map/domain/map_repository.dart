import '../../dictionary/domain/entities/word.dart';
import 'community.dart';
import 'map_outline.dart';

abstract class MapRepository {
  Future<MapOutline> getOutline();
  Future<List<Region>> getRegions();
  Future<List<Community>> getCommunities();

  /// Palabras con comunidad conocida; con [conceptId], solo ese significado.
  Future<List<Word>> getCommunityWords({String? conceptId});
  Future<String?> getMeaning(String conceptId);
}
