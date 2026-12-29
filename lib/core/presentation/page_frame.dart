import 'package:flutter/material.dart';
import '../../features/home/presentation/widgets/background.dart';

/// Cada pantalla lleva su propio fondo opaco. Si el fondo fuera compartido, la
/// pantalla anterior se vería detrás de la nueva durante la transición.
class PageFrame extends StatelessWidget {
  final Widget child;
  const PageFrame({super.key, required this.child});
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Stack(
      children: [
        const Positioned.fill(child: RepaintBoundary(child: Background())),
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: child,
            ),
          ),
        ),
      ],
    ),
  );
}
