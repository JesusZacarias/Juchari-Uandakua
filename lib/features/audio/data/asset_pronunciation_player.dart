import 'package:audioplayers/audioplayers.dart';
import '../domain/pronunciation_player.dart';

class AssetPronunciationPlayer implements PronunciationPlayer {
  final AudioPlayer _player = AudioPlayer();
  late final Future<void> _ready = _configure();

  AssetPronunciationPlayer() {
    // El catálogo guarda la ruta completa del recurso, con assets/ incluido.
    _player.audioCache = AudioCache(prefix: '');
  }

  /// Baja el volumen de otra música en lugar de detenerla.
  Future<void> _configure() => _player.setAudioContext(
    AudioContextConfig(focus: AudioContextConfigFocus.duckOthers).build(),
  );

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Future<void> play(String asset) async {
    await _ready;
    await _player.stop();
    await _player.play(AssetSource(asset));
  }

  @override
  Future<void> stop() => _player.stop();
}
