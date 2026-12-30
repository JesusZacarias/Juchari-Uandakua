import '../../domain/entities/word.dart';

/// Región primero y pueblo después: "Sierra o Meseta · Voz de Nurio".
///
/// El pueblo siempre se nombra, para no presentar lo que dijo una comunidad como
/// si fuera de toda la región.
String wordPlaces(Word word, {String? regionId}) {
  final byRegion = <String, List<Testimony>>{};
  for (final item in word.placesIn(regionId)) {
    (byRegion[item.regionName ?? 'Región sin registrar'] ??= []).add(item);
  }
  return [
    for (final MapEntry(key: region, value: items) in byRegion.entries)
      '$region · ${_communities(items)}',
  ].join('\n');
}

String _communities(List<Testimony> items) {
  final voices = {
    for (final item in items)
      if (item.audioAsset != null) item.communityName!,
  };
  final others = {for (final item in items) item.communityName!}
    ..removeAll(voices);
  return [
    if (voices.isNotEmpty) 'Voz de ${voices.join(', ')}',
    if (others.isNotEmpty)
      voices.isEmpty ? others.join(', ') : 'también en ${others.join(', ')}',
  ].join('; ');
}
