import '../strings.dart';
import 'achievements.dart';

/// Nivel del jugador: de Espectador a Productor, según partidas y puntos.
class PlayerLevel {
  final int index; // 0..5
  final int xp;
  final int floor; // xp donde empieza este nivel
  final int? next; // xp del siguiente nivel; null en el último

  const PlayerLevel(this.index, this.xp, this.floor, this.next);

  static const _keys = ['spectator', 'ticket', 'projectionist', 'editor', 'director', 'producer'];
  static const thresholds = [0, 40, 120, 300, 700, 1500];

  String get name => tr('level_${_keys[index]}');
  bool get isMax => next == null;
  double get progress => next == null ? 1 : ((xp - floor) / (next! - floor)).clamp(0.0, 1.0);
  int get remaining => next == null ? 0 : next! - xp;

  /// Cada partida cuenta 5 y cada punto, 1, más los puntos extra de los logros.
  static int xpOf(AchievementProgress p) =>
      (p.values['games'] ?? 0) * 5 + (p.values['points'] ?? 0) + p.bonusPoints;

  static PlayerLevel of(AchievementProgress p) {
    final xp = xpOf(p);
    var i = 0;
    for (var k = 0; k < thresholds.length; k++) {
      if (xp >= thresholds[k]) i = k;
    }
    final next = i + 1 < thresholds.length ? thresholds[i + 1] : null;
    return PlayerLevel(i, xp, thresholds[i], next);
  }
}
