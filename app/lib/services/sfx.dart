import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Efectos de sonido originales (claqueta, acierto, fallo, subida de nivel).
class Sfx {
  Sfx._();
  static final Sfx instance = Sfx._();

  static const _key = 'sfx_enabled';
  bool enabled = true;
  bool _loaded = false;
  final AudioPlayer _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      enabled = p.getBool(_key) ?? true;
    } catch (_) {}
  }

  Future<void> setEnabled(bool v) async {
    enabled = v;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_key, v);
    } catch (_) {}
  }

  Future<void> _play(String name) async {
    await load();
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sfx/$name.wav'), volume: 0.7);
    } catch (_) {}
  }

  void clap() => _play('clap');
  void ok() => _play('ok');
  void bad() => _play('bad');
  void level() => _play('level');
}
