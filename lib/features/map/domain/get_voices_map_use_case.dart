import '../../dictionary/domain/entities/word.dart';
import 'community.dart';
import 'map_outline.dart';
import 'map_repository.dart';

class VoicesMap {
  final MapOutline outline;
  final List<Region> regions;
  final List<Community> communities;

  /// Palabras con al menos un pueblo conocido.
  final List<Word> words;

  /// Significado que se compara; null cuando se muestra todo el acervo.
  final String? meaning;
  const VoicesMap({
    required this.outline,
    required this.regions,
    required this.communities,
    required this.words,
    this.meaning,
  });

  List<Word> wordsOf(Region region) =>
      words.where((word) => word.placesIn(region.id).isNotEmpty).toList();
  bool hasWords(Community community) => words.any(
    (word) => word.testimonies.any((item) => item.communityId == community.id),
  );

  /// La primera región con palabras o, si no hay, la primera con un pueblo.
  Region? get initialRegion =>
      regions.where((region) => wordsOf(region).isNotEmpty).firstOrNull ??
      regions
          .where(
            (region) => communities.any((item) => item.regionId == region.id),
          )
          .firstOrNull ??
      regions.firstOrNull;
}

/// Reúne el mapa, las regiones y las palabras que tienen pueblo.
class GetVoicesMapUseCase {
  final MapRepository repository;
  GetVoicesMapUseCase(this.repository);

  Future<VoicesMap> call({String? conceptId}) async => VoicesMap(
    outline: await repository.getOutline(),
    regions: await repository.getRegions(),
    communities: await repository.getCommunities(),
    words: await repository.getCommunityWords(conceptId: conceptId),
    meaning: conceptId == null ? null : await repository.getMeaning(conceptId),
  );
}
