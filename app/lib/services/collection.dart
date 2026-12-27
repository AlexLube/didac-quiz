import 'package:shared_preferences/shared_preferences.dart';

import '../data/characters.dart';
import 'achievements.dart';

/// Estado local de la colección: avatar elegido y último personaje ya celebrado.
class Collection {
  Collection._();
  static final Collection instance = Collection._();

  static const _avatarKey = 'avatar_character';
  static const _seenKey = 'characters_seen';

  static const _winsKey = 'moviola_wins';
  static int _wins = 0;

  /// Partidas que cuentan para desbloquear: retos jugados y victorias en «La moviola».
  static int games() => (Achievements.instance.progress.values['games'] ?? 0) + _wins;

  Future<void> _loadWins() async {
    try {
      _wins = (await SharedPreferences.getInstance()).getInt(_winsKey) ?? 0;
    } catch (_) {}
  }

  Future<void> addWin() async {
    await _loadWins();
    _wins++;
    try {
      await (await SharedPreferences.getInstance()).setInt(_winsKey, _wins);
    } catch (_) {}
  }

  static List<CineCharacter> unlocked() =>
      cineCharacters.where((c) => c.unlockedWith(games())).toList();

  Future<String?> avatarId() async {
    try {
      return (await SharedPreferences.getInstance()).getString(_avatarKey);
    } catch (_) {
      return null;
    }
  }

  Future<CineCharacter?> avatar() async {
    await _loadWins();
    final id = await avatarId();
    if (id == null) return null;
    final c = cineCharacters.where((c) => c.asset == id).firstOrNull;
    return c != null && c.unlockedWith(games()) ? c : null;
  }

  Future<void> setAvatar(CineCharacter? c) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (c == null) {
        await p.remove(_avatarKey);
      } else {
        await p.setString(_avatarKey, c.asset);
      }
    } catch (_) {}
  }

  /// Personajes desbloqueados desde la última vez que se celebró (como mucho, los 3 últimos).
  Future<List<CineCharacter>> takeNew() async {
    await _loadWins();
    try {
      final p = await SharedPreferences.getInstance();
      final all = unlocked();
      final seen = p.getInt(_seenKey);
      await p.setInt(_seenKey, all.length);
      if (seen == null && all.isEmpty) return [];
      final fresh = all.skip(seen ?? 0).toList();
      return fresh.length > 3 ? fresh.sublist(fresh.length - 3) : fresh;
    } catch (_) {
      return [];
    }
  }
}
