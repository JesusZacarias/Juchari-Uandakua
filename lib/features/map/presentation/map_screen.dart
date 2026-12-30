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

  Region? _selected(VoicesMap map) =>
      map.regions.where((region) => region.id == _selectedId).firstOrNull ??
      map.initialRegion;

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
        subtitle: 'Cada región tiene su forma de decirlo.',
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
          onSelected: (community) =>
              setState(() => _selectedId = community.regionId),
        ),
        const SizedBox(height: 8),
        Text(
          'Contornos municipales simplificados. Fuente: ${map.outline.source}. '
          'No señalan límites entre formas de hablar.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final region in map.regions)
              ChoiceChip(
                key: Key('region-${region.id}'),
                label: Text(region.name),
                selected: region.id == selected?.id,
                onSelected: (_) => setState(() => _selectedId = region.id),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (selected != null) ..._region(map, selected),
      ],
    );
  }

  List<Widget> _region(VoicesMap map, Region region) {
    final words = map.wordsOf(region);
    final communities = map.communities
        .where((community) => community.regionId == region.id)
        .map((community) => community.name)
        .join(', ');
    return [
      AppSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(region.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              communities.isEmpty
                  ? 'Todavía no participa ningún pueblo.'
                  : 'Pueblos participantes: $communities',
            ),
            if (words.isEmpty) ...[
              const SizedBox(height: 16),
              Text(
                map.meaning == null
                    ? 'Aún no tenemos palabras de esta región.'
                    : 'Aún no sabemos cómo se dice en esta región.',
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
      for (final word in words) WordCard(word: word, regionId: region.id),
    ];
  }
}
