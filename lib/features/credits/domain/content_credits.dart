class ContentSource {
  final String id, title, author, publisher, edition, url;
  const ContentSource({
    required this.id,
    required this.title,
    required this.author,
    required this.publisher,
    required this.edition,
    required this.url,
  });
}

class WordReference {
  final ContentSource source;
  final int? page;
  const WordReference(this.source, this.page);
}

class ContentCredits {
  final List<ContentSource> sources;

  /// Una palabra puede tener varias: quien la dice y el libro que coincide.
  final Map<String, List<WordReference>> references;
  const ContentCredits(this.sources, this.references);
}

abstract class CreditsRepository {
  Future<ContentCredits> load();
}
