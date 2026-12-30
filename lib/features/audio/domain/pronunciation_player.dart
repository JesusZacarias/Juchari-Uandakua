/// Reproduce una grabación a la vez, incluida en la app.
abstract class PronunciationPlayer {
  /// Avisa cuando una grabación termina por sí sola.
  Stream<void> get onComplete;
  Future<void> play(String asset);
  Future<void> stop();
}
