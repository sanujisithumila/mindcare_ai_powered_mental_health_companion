import 'package:audioplayers/audioplayers.dart';

class AudioService {
  // Singleton
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();

  AudioPlayer get player => _player;

  // Play an audio file (asset)
  Future<void> play(String assetPath) async {
    await _player.play(AssetSource(assetPath));
  }

  // Stop audio
  Future<void> stop() async {
    await _player.stop();
  }
}
