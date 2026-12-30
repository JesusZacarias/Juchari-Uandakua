import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/const/app_colors.dart';
import '../../../../core/presentation/app_surface.dart';
import '../../domain/entities/word.dart';
import '../../../audio/presentation/pronunciation_button.dart';
import '../../../favorites/presentation/favorites_providers.dart';

class WordCard extends ConsumerWidget {
  final Word word;
  const WordCard({super.key, required this.word});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesControllerProvider);
    final saved = favorites.ids.contains(word.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppSurface(
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () =>
                    context.push('/dictionary/${Uri.encodeComponent(word.id)}'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 8, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.wordPur,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        word.wordEs,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (word.audioAsset case final asset?)
              PronunciationButton(asset: asset, wordPur: word.wordPur),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                key: Key('favorite-${word.id}'),
                tooltip: saved
                    ? 'Quitar ${word.wordPur} de favoritos'
                    : 'Guardar ${word.wordPur} en favoritos',
                isSelected: saved,
                icon: const Icon(Icons.star_border_rounded),
                selectedIcon: const Icon(Icons.star_rounded),
                color: const Color(0xFF99751F),
                iconSize: 34,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
