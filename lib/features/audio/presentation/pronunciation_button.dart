import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_providers.dart';

/// Botón para escuchar una palabra. Se dibuja solo si existe la grabación.
class PronunciationButton extends ConsumerWidget {
  final String asset, wordPur;

  /// Con texto en el detalle; solo el ícono en las listas.
  final bool extended;
  const PronunciationButton({
    super.key,
    required this.asset,
    required this.wordPur,
    this.extended = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(pronunciationControllerProvider) == asset;
    final icon = Icon(playing ? Icons.stop_rounded : Icons.volume_up_rounded);
    Future<void> onPressed() async {
      final ok = await ref
          .read(pronunciationControllerProvider.notifier)
          .toggle(asset);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos reproducir esta voz.')),
        );
      }
    }

    if (extended) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: icon,
        label: Text(playing ? 'Detener' : 'Escuchar'),
      );
    }
    return IconButton(
      tooltip: playing ? 'Detener $wordPur' : 'Escuchar $wordPur',
      iconSize: 30,
      onPressed: onPressed,
      icon: icon,
    );
  }
}
