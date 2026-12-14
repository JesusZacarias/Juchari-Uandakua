import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CustomNavigatorBar extends StatelessWidget {
  final String location;
  const CustomNavigatorBar({super.key, required this.location});
  @override
  Widget build(BuildContext context) {
    final index =
        location.startsWith('/dictionary') || location == '/categories'
        ? 1
        : location.startsWith('/favorites')
        ? 2
        : location.startsWith('/credits')
        ? 3
        : 0;
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: NavigationBar(
          selectedIndex: index,
          height: 80,
          labelBehavior: compact
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) =>
              context.go(['/', '/dictionary', '/favorites', '/credits'][i]),
          destinations: const [
            NavigationDestination(
              key: Key('nav-home'),
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Inicio',
            ),
            NavigationDestination(
              key: Key('nav-dictionary'),
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories),
              label: 'Diccionario',
            ),
            NavigationDestination(
              key: Key('nav-favorites'),
              icon: Icon(Icons.star_outline_rounded),
              selectedIcon: Icon(Icons.star_rounded),
              label: 'Favoritos',
            ),
            NavigationDestination(
              key: Key('nav-credits'),
              icon: Icon(Icons.info_outline_rounded),
              selectedIcon: Icon(Icons.info_rounded),
              label: 'Créditos',
            ),
          ],
        ),
      ),
    );
  }
}
