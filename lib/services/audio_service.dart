import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final AudioPlayer _bgPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  void startBgMusic() {
    _bgPlayer.stop();
    _bgPlayer.setReleaseMode(ReleaseMode.loop);
    _bgPlayer.play(
      volume: 0.4,
      AssetSource('bg.wav'),
      mode: PlayerMode.mediaPlayer,
      ctx: AudioContext(
        android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ),
    );
  }

  void stopBgMusic() {
    _bgPlayer.stop();
  }

  void playTap() {
    _sfxPlayer.stop().then((_) =>
        _sfxPlayer.play(AssetSource('tap.wav'), mode: PlayerMode.lowLatency));
  }

  void playYay() {
    _sfxPlayer.stop().then((_) =>
        _sfxPlayer.play(AssetSource('yay.wav'), mode: PlayerMode.lowLatency));
  }

  void startBgLoop() {
    _bgPlayer.setReleaseMode(ReleaseMode.loop);
    _bgPlayer.play(
      volume: 0.4,
      AssetSource('bg.wav'),
      mode: PlayerMode.mediaPlayer,
      ctx: AudioContext(
        android: AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ),
    );
  }

  void dispose() {
    _bgPlayer.dispose();
    _sfxPlayer.dispose();
  }
}
