import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/app_shell.dart';
import '../presentation/page_frame.dart';
import '../presentation/status_panel.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/dictionary/presentation/screens/dictionary_screen.dart';
import '../../features/dictionary/presentation/screens/word_detail_screen.dart';
import '../../features/dictionary/presentation/screens/categories_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/map/presentation/map_screen.dart';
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
          pageBuilder: (context, state) => _tab(state, const HomeScreen()),
        ),
        GoRoute(
          path: '/dictionary',
          pageBuilder: (context, state) => _tab(
            state,
            DictionaryScreen(
              key: ValueKey(state.uri.toString()),
              initialQuery: state.uri.queryParameters['q'] ?? '',
              initialCategory: state.uri.queryParameters['category'],
            ),
          ),
          routes: [
            GoRoute(
              path: ':id',
              pageBuilder: (context, state) => _detail(
                state,
                WordDetailScreen(wordId: state.pathParameters['id']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/categories',
          pageBuilder: (context, state) =>
              _detail(state, const CategoriesScreen()),
        ),
        GoRoute(
          path: '/map',
          pageBuilder: (context, state) => _detail(
            state,
            MapScreen(
              key: ValueKey(state.uri.toString()),
              conceptId: state.uri.queryParameters['concept'],
            ),
          ),
        ),
        GoRoute(
          path: '/favorites',
          pageBuilder: (context, state) => _tab(state, const FavoritesScreen()),
        ),
        GoRoute(
          path: '/credits',
          pageBuilder: (context, state) => _tab(state, const CreditsScreen()),
        ),
      ],
    ),
  ],
);

/// Secciones de la barra inferior: el cambio es inmediato, sin animación.
Page<void> _tab(GoRouterState state, Widget child) => NoTransitionPage(
  key: state.pageKey,
  child: PageFrame(child: child),
);

/// Pantallas que se abren desde otra: usan la transición propia del sistema y,
/// en iPhone, permiten volver deslizando desde el borde.
Page<void> _detail(GoRouterState state, Widget child) => MaterialPage(
  key: state.pageKey,
  child: PageFrame(child: child),
);

final appRouters = createAppRouter();
