import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/app_surface.dart';
import '../../../../core/presentation/status_panel.dart';
import '../../domain/entities/word.dart';
import '../providers/dictionary_providers.dart';
import '../widgets/word_card.dart';
import '../../../audio/presentation/pronunciation_button.dart';
import '../../../favorites/presentation/favorites_providers.dart';
import '../../../credits/presentation/credits_providers.dart';

class WordDetailScreen extends ConsumerWidget {
  final String wordId;
  const WordDetailScreen({super.key, required this.wordId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesControllerProvider);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/dictionary');
              }
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Diccionario'),
          ),
        ),
        const SizedBox(height: 24),
        ref
            .watch(wordDetailProvider(wordId))
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => StatusPanel(
                title: 'No pudimos abrir esta palabra',
                message: 'Vuelve a intentarlo.',
                onAction: () => ref.invalidate(wordDetailProvider(wordId)),
              ),
              data: (detail) {
                if (detail == null) {
                  return StatusPanel(
                    title: 'Palabra no encontrada',
                    message: 'Esta entrada no está disponible en el catálogo.',
                    actionLabel: 'Volver al diccionario',
                    onAction: () => context.go('/dictionary'),
                  );
                }
                final word = detail.word;
                final saved = favorites.ids.contains(word.id);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "P’URHÉPECHA",
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            word.wordPur,
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            word.wordEs,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 20),
                          if (detail.category != null)
                            Chip(
                              label: Text(detail.category!.nameEs),
                              avatar: const Icon(Icons.spa_outlined, size: 18),
                            ),
                          if (word.origin == WordOrigin.loan) ...[
                            const SizedBox(height: 12),
                            const Text('Palabra adaptada del español.'),
                          ],
                          if (word.phonetic?.isNotEmpty ?? false) ...[
                            const SizedBox(height: 16),
                            Text('Pronunciación escrita: ${word.phonetic}'),
                          ],
                          const SizedBox(height: 16),
                          if (word.voiceIn() case final asset?)
                            PronunciationButton(
                              asset: asset,
                              wordPur: word.wordPur,
                              extended: true,
                            )
                          else
                            const Text(
                              'Todavía no tenemos la voz de esta palabra.',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const Key('detail-favorite'),
                      onPressed:
                          !favorites.initialized ||
                              favorites.isLoading ||
                              favorites.pending.contains(word.id)
                          ? null
                          : () async {
                              final ok = await ref
                                  .read(favoritesControllerProvider.notifier)
                                  .toggle(word);
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'No se guardó el cambio. Inténtalo de nuevo.',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: Icon(
                        saved ? Icons.star_rounded : Icons.star_border_rounded,
                      ),
                      label: Text(
                        saved ? 'Quitar de favoritos' : 'Guardar en favoritos',
                      ),
                    ),
                    if (favorites.error != null)
                      TextButton(
                        onPressed: () => ref
                            .read(favoritesControllerProvider.notifier)
                            .load(),
                        child: const Text('Reintentar favoritos'),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('detail-map'),
                      onPressed: () => context.push(
                        Uri(
                          path: '/map',
                          queryParameters: {'concept': word.conceptId},
                        ).toString(),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Ver en el mapa'),
                    ),
                    const SizedBox(height: 20),
                    _Places(word),
                    if (detail.otherForms.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'También se dice',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      for (final form in detail.otherForms)
                        WordCard(word: form),
                    ],
                    const SizedBox(height: 20),
                    AppSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'En contexto',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          if (detail.examples.isEmpty)
                            const Text(
                              'Todavía no tenemos ejemplos documentados para esta palabra.',
                            )
                          else
                            for (final example in detail.examples)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      example.examplePur,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    Text(example.exampleEs),
                                  ],
                                ),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ref
                        .watch(contentCreditsProvider)
                        .when(
                          loading: () => const LinearProgressIndicator(),
                          error: (error, stack) => TextButton(
                            onPressed: () =>
                                ref.invalidate(contentCreditsProvider),
                            child: const Text('Reintentar carga de la fuente'),
                          ),
                          data: (credits) {
                            final references =
                                credits.references[word.id] ?? const [];
                            return AppSurface(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Fuentes de esta palabra',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  if (references.isEmpty)
                                    const Text(
                                      'Referencia pendiente de incorporar.',
                                    ),
                                  for (final item in references)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        '${item.source.author} · ${item.source.title}${item.page == null ? '' : ' · p. ${item.page}'}',
                                      ),
                                    ),
                                  TextButton(
                                    onPressed: () => context.go('/credits'),
                                    child: const Text('Ver créditos y fuentes'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                  ],
                );
              },
            ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Pueblos que dicen la palabra así, con su voz cuando existe.
class _Places extends StatelessWidget {
  final Word word;
  const _Places(this.word);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final places = word.placesIn().toList();
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dónde se dice así', style: theme.titleLarge),
          const SizedBox(height: 12),
          if (places.isEmpty)
            const Text(
              'Comunidad sin registrar. La escritura es la de la fuente '
              'consultada y falta que una comunidad la confirme.',
            ),
          for (final item in places)
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.regionName ?? 'Región sin registrar',
                          style: theme.titleMedium,
                        ),
                        Text(
                          '${item.audioAsset == null ? '' : 'Voz de '}'
                          '${item.communityName} · '
                          '${item.isReviewed ? 'confirmada' : 'por confirmar'}',
                        ),
                      ],
                    ),
                  ),
                ),
                if (item.audioAsset case final asset?)
                  PronunciationButton(asset: asset, wordPur: word.wordPur),
              ],
            ),
        ],
      ),
    );
  }
}
