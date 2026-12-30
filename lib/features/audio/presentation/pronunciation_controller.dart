import 'dart:async';
import 'package:flutter_riverpod/legacy.dart';
import '../domain/pronunciation_player.dart';

/// El estado es la grabación que suena, o null si no suena ninguna.
class PronunciationController extends StateNotifier<String?> {
  final PronunciationPlayer player;
  late final StreamSubscription<void> _completed;
  int _request = 0;

  PronunciationController(this.player) : super(null) {
    _completed = player.onComplete.listen((_) => state = null);
  }

  /// Reproduce [asset] o lo detiene si ya suena. Devuelve false si falló.
  Future<bool> toggle(String asset) async {
    final request = ++_request;
    final stopping = state == asset;
    state = stopping ? null : asset;
    try {
      await (stopping ? player.stop() : player.play(asset));
      return true;
    } catch (_) {
      // Si ya se pidió otra grabación, este fallo no debe apagarla.
      if (!mounted || request != _request) return true;
      state = null;
      return false;
    }
  }

  @override
  void dispose() {
    _completed.cancel();
    super.dispose();
  }
}
