import '../../dictionary/domain/entities/word.dart';
import 'community.dart';
import 'map_outline.dart';
import 'map_repository.dart';

class VoicesMap {
  final MapOutline outline;
  final List<Community> communities;

  /// Significado que se compara; null cuando se muestra todo el acervo.
  final String? meaning;
  final Map<String, List<Word>> _words;
  VoicesMap(this.outline, this.communities, this._words, {this.meaning});

  List<Word> wordsOf(Community community) => _words[community.id] ?? const [];
  bool hasVoice(Community community) => wordsOf(community).isNotEmpty;
}

/// Reúne el mapa y agrupa las palabras por comunidad.
class GetVoicesMapUseCase {
  final MapRepository repository;
  GetVoicesMapUseCase(this.repository);

  Future<VoicesMap> call({String? conceptId}) async {
    final words = <String, List<Word>>{};
    for (final word in await repository.getCommunityWords(
      conceptId: conceptId,
    )) {
      final community = word.communityId;
      if (community != null) (words[community] ??= []).add(word);
    }
    return VoicesMap(
      await repository.getOutline(),
      await repository.getCommunities(),
      words,
      meaning: conceptId == null
          ? null
          : await repository.getMeaning(conceptId),
    );
  }
}
