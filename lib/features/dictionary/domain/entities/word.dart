/// Una forma: manera concreta de decir y escribir un significado.
abstract class Word {
  final String id;
  final String wordPur;
  final String wordEs;
  final String? phonetic;
  final String categoryId;
  final String conceptId;
  final WordOrigin? origin;
  final List<Testimony> testimonies;
  Word({
    required this.id,
    required this.wordPur,
    required this.wordEs,
    this.phonetic,
    required this.categoryId,
    required this.conceptId,
    this.origin,
    this.testimonies = const [],
  });

  /// Testimonios con pueblo conocido; con [regionId], solo los de esa región.
  Iterable<Testimony> placesIn([String? regionId]) => testimonies.where(
    (item) =>
        item.communityId != null &&
        (regionId == null || item.regionId == regionId),
  );

  /// Primera grabación disponible; con [regionId], solo de esa región.
  String? voiceIn([String? regionId]) => testimonies
      .where((item) => regionId == null || item.regionId == regionId)
      .map((item) => item.audioAsset)
      .nonNulls
      .firstOrNull;
}

/// Un préstamo adaptado del español es una forma tan válida como las demás.
enum WordOrigin { purepecha, loan }

/// Quién o qué respalda una forma: un pueblo, una voz o un libro.
class Testimony {
  /// Null cuando la fuente no indica de qué comunidad es la palabra.
  final String? communityId, communityName;
  final String? regionId, regionName;

  /// Ruta de la grabación incluida en la app; null si no hay voz.
  final String? audioAsset;
  final bool isReviewed;
  const Testimony({
    this.communityId,
    this.communityName,
    this.regionId,
    this.regionName,
    this.audioAsset,
    this.isReviewed = false,
  });
}
