import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/di/injection_container.dart';
import '../domain/pronunciation_player.dart';
import 'pronunciation_controller.dart';

final pronunciationPlayerProvider = Provider<PronunciationPlayer>(
  (ref) => sl(),
);

final pronunciationControllerProvider =
    StateNotifierProvider<PronunciationController, String?>(
      (ref) => PronunciationController(ref.watch(pronunciationPlayerProvider)),
    );
