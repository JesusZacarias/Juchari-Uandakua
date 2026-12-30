import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/presentation/page_heading.dart';
import '../../../core/presentation/app_surface.dart';
import '../../../core/presentation/status_panel.dart';
import 'credits_providers.dart';

class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
    children: [
      const PageHeading(
        title: 'Créditos y fuentes',
        subtitle:
            'Nuestra palabra tiene historia. Reconocemos a quienes la comparten.',
      ),
      AppSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Juchári Uandákua',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            const Text(
              'Un espacio para acercarnos a la lengua P’urhépecha, consultar palabras y conservarlas cerca, incluso sin conexión.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Fuentes consultadas',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 14),
      ref
          .watch(contentCreditsProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => StatusPanel(
              title: 'No pudimos cargar las fuentes',
              message: 'El diccionario sigue disponible.',
              onAction: () => ref.invalidate(contentCreditsProvider),
            ),
            data: (credits) => credits.sources.isEmpty
                ? const StatusPanel(
                    title: 'Fuentes por incorporar',
                    message: 'Aquí se mostrarán las referencias del catálogo.',
                  )
                : Column(
                    children: [
                      for (final source in credits.sources)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AppSurface(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Las voces de colaboradores no tienen enlace.
                                Icon(
                                  source.url.isEmpty
                                      ? Icons.record_voice_over_rounded
                                      : Icons.menu_book_rounded,
                                  size: 32,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  source.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  source.author,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                if (source.publisher.isNotEmpty)
                                  Text(source.publisher),
                                if (source.edition.isNotEmpty)
                                  Text(source.edition),
                                if (source.url.isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  SelectableText(
                                    source.url,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  TextButton.icon(
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: source.url),
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Enlace copiado'),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Copiar enlace de la fuente',
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
      const SizedBox(height: 8),
      AppSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Voces y colaboración',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Este espacio reconocerá a las personas que aporten palabras, revisiones y conocimientos, con su consentimiento.',
            ),
            const SizedBox(height: 10),
            const Text(
              'El catálogo inicial está documentado en una publicación. La revisión con hablantes de la comunidad está pendiente.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const AppSurface(
        child: Text(
          'Respetamos las distintas formas de hablar y escribir. Conservamos la grafía de cada fuente sin presentarla como la única forma válida.',
        ),
      ),
      const SizedBox(height: 28),
    ],
  );
}
