import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/content_credits.dart';

class AssetCreditsRepository implements CreditsRepository {
  final AssetBundle bundle;
  AssetCreditsRepository(this.bundle);
  @override
  Future<ContentCredits> load() async {
    final data =
        jsonDecode(await bundle.loadString('assets/content/catalog.json'))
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
    final references = <String, List<WordReference>>{};
    for (final row in data['testimonies'] as List) {
      final source = byId[row['source_id']];
      if (source != null) {
        (references[row['word_id'] as String] ??= []).add(
          WordReference(source, row['source_page'] as int?),
        );
      }
    }
    return ContentCredits(
      List.unmodifiable(sources),
      Map.unmodifiable(references),
    );
  }
}
