/// Reglas de «La moviola», sin interfaz ni red (para poder probarlas).
class MoviolaCard {
  final String imageUrl;
  final String attribution;
  final Object? title;
  final int year;
  final String? trailerId;
  final int trailerStart, trailerEnd;

  /// Pistas de pago: «director», «cast» y «audio» (dirección de la banda sonora).
  final Map<String, String> hints;

  const MoviolaCard({
    required this.imageUrl,
    required this.year,
    this.title,
    this.attribution = '',
    this.trailerId,
    this.trailerStart = 0,
    this.trailerEnd = 0,
    this.hints = const {},
  });

  factory MoviolaCard.fromJson(Map<String, dynamic> j) {
    final t = j['trailer'] is Map ? j['trailer'] as Map : const {};
    return MoviolaCard(
      imageUrl: '${j['image_url']}',
      attribution: '${j['attribution'] ?? ''}',
      title: j['title'],
      year: (j['year'] as num).toInt(),
      trailerId: t['youtube'] as String?,
      trailerStart: (t['start'] as num?)?.toInt() ?? 0,
      trailerEnd: (t['end'] as num?)?.toInt() ?? 0,
      hints: j['hints'] is Map ? (j['hints'] as Map).map((k, v) => MapEntry('$k', '$v')) : const {},
    );
  }
}

class MoviolaPlayer {
  final String name;
  /// Línea de tiempo, siempre ordenada por año.
  final List<MoviolaCard> line = [];
  int tokens = 2;
  int lives = 3;
  MoviolaPlayer(this.name);

  bool fits(MoviolaCard c, int slot) =>
      (slot == 0 || line[slot - 1].year <= c.year) && (slot == line.length || c.year <= line[slot].year);
}

class MoviolaGame {
  static const maxTokens = 5;

  final List<MoviolaPlayer> players;
  final int target;
  final List<MoviolaCard> _deck;

  int turn = 0;
  MoviolaCard? current;
  /// null mientras no se ha colocado la carta actual.
  bool? lastCorrect;
  bool usedTrailer = false;
  bool bonusClaimed = false;
  bool over = false;
  MoviolaPlayer? winner;
  /// Tras un fallo en grupo: otro puede gastar una ficha y llevarse la carta.
  bool stealing = false;
  final Set<String> boughtHints = {};

  MoviolaGame(List<String> names, List<MoviolaCard> deck, {this.target = 10})
      : players = [for (final n in names) MoviolaPlayer(n)],
        _deck = List.of(deck) {
    if (players.isEmpty || _deck.length <= players.length) {
      throw ArgumentError('Faltan jugadores o cartas');
    }
    for (final p in players) {
      p.line.add(_deck.removeLast());
    }
    current = _deck.removeLast();
  }

  MoviolaPlayer get player => players[turn];
  bool get solo => players.length == 1;
  bool get placed => lastCorrect != null;
  /// ¿Se puede enseñar ya título y año?
  bool get revealed => placed && !stealing;
  List<MoviolaPlayer> get thieves => [for (final p in players) if (p != player && p.tokens > 0) p];
  int get cardsLeft => _deck.length;

  /// Coloca la carta actual en el hueco [slot] (0 = antes de la primera).
  /// [blind]: se colocó con el fotograma sin enfocar; si acierta, gana una ficha.
  bool place(int slot, {bool blind = false}) {
    final card = current;
    if (card == null || placed || over) return false;
    final ok = player.fits(card, slot);
    lastCorrect = ok;
    if (ok) {
      player.line.insert(slot, card);
      if (blind && player.tokens < maxTokens) player.tokens++;
      if (player.line.length >= target) _finish(player);
    } else if (solo) {
      player.lives--;
      if (player.lives <= 0) _finish(null);
    } else {
      stealing = thieves.isNotEmpty;
    }
    return ok;
  }

  bool steal(MoviolaPlayer thief, int slot) {
    if (!stealing || !thieves.contains(thief)) return false;
    thief.tokens--;
    stealing = false;
    final ok = thief.fits(current!, slot);
    if (ok) {
      thief.line.insert(slot, current!);
      if (thief.line.length >= target) _finish(thief);
    }
    return ok;
  }

  void declineSteal() => stealing = false;

  bool canBuy(String hint) =>
      !placed && !over && player.tokens > 0 && !boughtHints.contains(hint) && current!.hints.containsKey(hint);

  void buy(String hint) {
    if (!canBuy(hint)) return;
    player.tokens--;
    boughtHints.add(hint);
  }

  /// Ficha extra por decir el título antes de destapar (lo confirma la mesa).
  /// No vale si se ha usado el tráiler, que enseña el título.
  bool get canClaimBonus => revealed && !usedTrailer && !bonusClaimed && player.tokens < maxTokens;

  void claimBonus() {
    if (!canClaimBonus) return;
    player.tokens++;
    bonusClaimed = true;
  }

  /// Gasta una ficha para cambiar de fotograma.
  bool get canSkip => !placed && !over && player.tokens > 0 && _deck.isNotEmpty;

  void skip() {
    if (!canSkip) return;
    player.tokens--;
    current = _deck.removeLast();
    usedTrailer = false;
    boughtHints.clear();
  }

  /// Descarta sin coste una carta cuya imagen no carga.
  void discardBroken() {
    if (!placed && !over) _draw();
  }

  void next() {
    if (!revealed || over) return;
    turn = (turn + 1) % players.length;
    _draw();
  }

  void _draw() {
    if (_deck.isEmpty) {
      // Sin cartas: gana quien tenga la línea más larga (si hay una sola).
      final best = players.map((p) => p.line.length).reduce((a, b) => a > b ? a : b);
      final top = players.where((p) => p.line.length == best).toList();
      _finish(!solo && top.length == 1 ? top.first : null);
      return;
    }
    current = _deck.removeLast();
    lastCorrect = null;
    usedTrailer = false;
    bonusClaimed = false;
    boughtHints.clear();
  }

  void _finish(MoviolaPlayer? w) {
    over = true;
    winner = w;
  }
}
