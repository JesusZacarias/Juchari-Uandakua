import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/content_credits.dart';

class AssetCreditsRepository implements CreditsRepository {
  final AssetBundle bundle;
  AssetCreditsRepository(this.bundle);
  @override
  Future<ContentCredits> load() async {
    final data =
        jsonDecode(await bundle.loadString('assets/content/dictionary_v1.json'))
            as Map<String, dynamic>;
    final sources = (data['sources'] as List)
        .map(
          (row) => ContentSource(
            id: row['id'] as String,
            title: row['title'] as String,
            author: row['author'] as String? ?? '',
            publisher: row['publisher'] as String? ?? '',
            edition: row['edition'] as String? ?? '',
            url: row['url'] as String? ?? '',
          ),
        )
        .toList();
    final byId = {for (final source in sources) source.id: source};
    final references = <String, WordReference>{};
    for (final word in data['words'] as List) {
      final source = byId[word['source_id']];
      if (source != null) {
        references[word['id'] as String] = WordReference(
          source,
          word['source_page'] as int?,
        );
      }
    }
    return ContentCredits(
      List.unmodifiable(sources),
      Map.unmodifiable(references),
    );
  }
}
