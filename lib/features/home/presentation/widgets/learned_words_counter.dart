import 'package:flutter/material.dart';
import '../../../../core/presentation/app_surface.dart';

/// Conservamos el componente, pero no contamos consultas como aprendizaje.
class LearnedWordsCounter extends StatelessWidget {
  const LearnedWordsCounter({super.key});
  @override
  Widget build(BuildContext context) => AppSurface(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.offline_pin_outlined, color: Color(0xFF56736D)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tu lengua, cerca de ti',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Consulta el diccionario y guarda tus palabras sin conexión.',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
