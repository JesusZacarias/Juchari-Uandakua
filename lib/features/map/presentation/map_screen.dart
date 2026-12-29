import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/presentation/app_surface.dart';
import '../../../core/presentation/page_heading.dart';
import '../../../core/presentation/status_panel.dart';
import '../../dictionary/presentation/widgets/word_card.dart';
import '../domain/community.dart';
import '../domain/get_voices_map_use_case.dart';
import 'community_map.dart';
import 'map_providers.dart';

class MapScreen extends ConsumerStatefulWidget {
  final String? conceptId;
  const MapScreen({super.key, this.conceptId});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  String? _selectedId;

  Community? _selected(VoicesMap map) {
    if (map.communities.length == 1) return map.communities.single;
    return map.communities.where((c) => c.id == _selectedId).firstOrNull;
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      if (context.canPop())
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Volver'),
          ),
        ),
      const PageHeading(
        title: 'Mapa de voces',
        subtitle: 'Cada pueblo tiene su forma de decirlo.',
      ),
      ref
          .watch(voicesMapProvider(widget.conceptId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => StatusPanel(
              title: 'No pudimos cargar el mapa',
              message: 'Inténtalo de nuevo.',
              onAction: () =>
                  ref.invalidate(voicesMapProvider(widget.conceptId)),
            ),
            data: _content,
          ),
    ],
  );

  Widget _content(VoicesMap map) {
    final selected = _selected(map);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (map.meaning != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              '¿Cómo se dice «${map.meaning}»?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        CommunityMap(
          map: map,
          selected: selected,
          onSelected: (community) => setState(() => _selectedId = community.id),
        ),
        const SizedBox(height: 8),
        Text(
          'Contornos municipales simplificados. Fuente: ${map.outline.source}. '
          'No señalan límites entre formas de hablar.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        if (selected == null)
          const AppSurface(
            child: Text('Toca un punto del mapa para conocer ese pueblo.'),
          )
        else
          ..._community(map, selected),
      ],
    );
  }

  List<Widget> _community(VoicesMap map, Community community) {
    final words = map.wordsOf(community);
    final region = community.region;
    return [
      AppSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(community.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Municipio de ${community.municipality}'
              '${region == null ? '' : ' · $region'}',
            ),
            if (words.isEmpty) ...[
              const SizedBox(height: 16),
              Text(
                map.meaning == null
                    ? 'Aún no tenemos la voz de este pueblo.'
                    : 'Aún no sabemos cómo se dice en este pueblo.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Estamos buscando a quienes quieran compartir y revisar sus palabras.',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      for (final word in words) WordCard(word: word),
    ];
  }
}
