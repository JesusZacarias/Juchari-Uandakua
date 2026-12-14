import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/header.dart';
import '../widgets/word_search.dart';
import '../widgets/dashboard.dart';
import '../widgets/learned_words_counter.dart';

class HomeScreen extends StatelessWidget {
  static const name = 'HomeScreen';
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
    children: [
      const Header(),
      WordSearch(
        fieldKey: const Key('home-search'),
        onSubmitted: (query) => context.go(
          Uri(
            path: '/dictionary',
            queryParameters: {'q': query.trim()},
          ).toString(),
        ),
      ),
      const SizedBox(height: 24),
      const Dashboard(),
      const SizedBox(height: 22),
      const LearnedWordsCounter(),
      const SizedBox(height: 12),
      TextButton.icon(
        onPressed: () => context.go('/credits'),
        icon: const Icon(Icons.favorite_border_rounded, size: 18),
        label: const Text('Conoce las voces y fuentes del proyecto'),
      ),
    ],
  );
}
