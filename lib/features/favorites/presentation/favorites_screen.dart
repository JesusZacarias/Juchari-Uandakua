import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/presentation/page_heading.dart';
import '../../../core/presentation/status_panel.dart';
import '../../dictionary/presentation/widgets/word_card.dart';
import 'favorites_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(favoritesControllerProvider);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          sliver: SliverList.list(
            children: [
              const PageHeading(
                title: 'Favoritos',
                subtitle: 'Palabras que quieres tener cerca.',
              ),
              if (state.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (state.error != null)
                StatusPanel(
                  title: 'No pudimos actualizar tus favoritos',
                  message: state.error!,
                  onAction: () =>
                      ref.read(favoritesControllerProvider.notifier).load(),
                )
              else if (state.words.isEmpty)
                StatusPanel(
                  icon: Icons.star_outline_rounded,
                  title: 'Tus palabras, siempre contigo',
                  message:
                      'Toca la estrella junto a una palabra para guardarla aquí. Podrás consultarla sin conexión.',
                  actionLabel: 'Explorar diccionario',
                  onAction: () => context.go('/dictionary'),
                ),
            ],
          ),
        ),
        if (!state.isLoading)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            sliver: SliverList.builder(
              itemCount: state.words.length,
              itemBuilder: (context, index) =>
                  WordCard(word: state.words[index]),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
