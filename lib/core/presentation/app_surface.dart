import 'package:flutter/material.dart';

class AppSurface extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  const AppSurface({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(22),
  });
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color ?? Colors.white.withValues(alpha: .86),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF62516E).withValues(alpha: .07),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      // El espacio interior pertenece al área recortada: así las esquinas
      // redondeadas no cortan las letras situadas al comienzo del contenido.
      child: Padding(padding: padding, child: child),
    ),
  );
}
