import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/app_shell.dart';
import '../presentation/status_panel.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/dictionary/presentation/screens/dictionary_screen.dart';
import '../../features/dictionary/presentation/screens/word_detail_screen.dart';
import '../../features/dictionary/presentation/screens/categories_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/credits/presentation/credits_screen.dart';

GoRouter createAppRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  errorBuilder: (context, state) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: StatusPanel(
          title: 'Esta página no está disponible',
          message: 'Puedes continuar desde Inicio.',
          actionLabel: 'Ir al inicio',
          onAction: () => context.go('/'),
        ),
      ),
    ),
  ),
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/',
          name: HomeScreen.name,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/dictionary',
          builder: (context, state) => DictionaryScreen(
            key: ValueKey(state.uri.toString()),
            initialQuery: state.uri.queryParameters['q'] ?? '',
            initialCategory: state.uri.queryParameters['category'],
          ),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) =>
                  WordDetailScreen(wordId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/categories',
          builder: (context, state) => const CategoriesScreen(),
        ),
        GoRoute(
          path: '/favorites',
          builder: (context, state) => const FavoritesScreen(),
        ),
        GoRoute(
          path: '/credits',
          builder: (context, state) => const CreditsScreen(),
        ),
      ],
    ),
  ],
);
final appRouters = createAppRouter();
