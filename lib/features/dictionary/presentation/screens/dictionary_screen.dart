import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/page_heading.dart';
import '../../../../core/presentation/status_panel.dart';
import '../../../home/presentation/widgets/word_search.dart';
import '../providers/dictionary_providers.dart';
import '../widgets/word_card.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  final String initialQuery;
  final String? initialCategory;
  const DictionaryScreen({
    super.key,
    this.initialQuery = '',
    this.initialCategory,
  });
  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  Timer? _debounce;
  bool _categoryApplied = false;
  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) {
        ref
            .read(dictionaryControllerProvider(widget.initialQuery).notifier)
            .searchWord(text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = dictionaryControllerProvider(widget.initialQuery);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    if (!_categoryApplied && !state.isLoading && state.error == null) {
      _categoryApplied = true;
      if (widget.initialCategory != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) controller.selectCategory(widget.initialCategory);
        });
      }
    }
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          sliver: SliverList.list(
            children: [
              const PageHeading(
                title: 'Diccionario',
                subtitle: "Cada palabra nos acerca.",
              ),
              WordSearch(
                fieldKey: const Key('dictionary-search'),
                initialValue: widget.initialQuery,
                onChanged: _search,
                onSubmitted: (query) {
                  _debounce?.cancel();
                  controller.searchWord(query);
                },
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push('/categories'),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text('Explorar categorías'),
                ),
              ),
              if (state.categories.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: state.categoryId == null,
                      onSelected: (_) => controller.selectCategory(null),
                    ),
                    for (final category in state.categories)
                      ChoiceChip(
                        label: Text(category.nameEs),
                        selected: state.categoryId == category.id,
                        onSelected: (_) =>
                            controller.selectCategory(category.id),
                      ),
                  ],
                ),
              const SizedBox(height: 20),
              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Buscando palabras',
                    ),
                  ),
                )
              else if (state.error != null)
                StatusPanel(
                  icon: Icons.cloud_off_rounded,
                  title: 'No pudimos cargar las palabras',
                  message: state.error!,
                  onAction: () => controller.initialize(),
                )
              else if (state.words.isEmpty)
                StatusPanel(
                  title: state.query.isEmpty && state.categoryId == null
                      ? 'El diccionario está por crecer'
                      : 'No encontramos esa palabra',
                  message: state.query.isEmpty && state.categoryId == null
                      ? 'Aquí aparecerán las palabras del catálogo.'
                      : 'Prueba otra escritura o selecciona otra categoría.',
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${state.words.length} ${state.words.length == 1 ? 'palabra' : 'palabras'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
        if (!state.isLoading && state.error == null)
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
