abstract class Word {
  final String id;
  final String wordPur;
  final String wordEs;
  final String? phonetic;
  final String categoryId;
  final String conceptId;

  /// Null cuando la fuente no indica de qué comunidad es la palabra.
  final String? communityId;
  final String? communityName;
  Word({
    required this.id,
    required this.wordPur,
    required this.wordEs,
    this.phonetic,
    required this.categoryId,
    required this.conceptId,
    this.communityId,
    this.communityName,
  });
}
