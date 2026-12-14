import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/page_heading.dart';
import '../../../../core/presentation/status_panel.dart';
import '../../../../core/presentation/app_surface.dart';
import '../providers/dictionary_providers.dart';
import '../../domain/use_cases/get_categories_use_case.dart';

final categoriesProvider = FutureProvider.autoDispose(
  (ref) => GetCategoriesUseCase(ref.watch(dictionaryRepositoryProvider))(),
);

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => context.go('/dictionary'),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Diccionario'),
        ),
      ),
      const PageHeading(
        title: 'Categorías',
        subtitle: 'Un tema, muchas palabras por descubrir.',
      ),
      ref
          .watch(categoriesProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => StatusPanel(
              title: 'No pudimos cargar las categorías',
              message: 'Inténtalo de nuevo.',
              onAction: () => ref.invalidate(categoriesProvider),
            ),
            data: (categories) => categories.isEmpty
                ? const StatusPanel(
                    title: 'Aún no hay categorías',
                    message: 'Aparecerán cuando se amplíe el catálogo.',
                  )
                : Column(
                    children: [
                      for (final category in categories)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: AppSurface(
                            padding: EdgeInsets.zero,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                              leading: const Icon(Icons.spa_outlined),
                              title: Text(category.nameEs),
                              subtitle: category.namePur.isEmpty
                                  ? null
                                  : Text(category.namePur),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.go(
                                Uri(
                                  path: '/dictionary',
                                  queryParameters: {'category': category.id},
                                ).toString(),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
    ],
  );
}
