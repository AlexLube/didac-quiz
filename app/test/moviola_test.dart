import 'package:didac_quiz/services/moviola.dart';
import 'package:flutter_test/flutter_test.dart';

MoviolaCard c(int year) => MoviolaCard(imageUrl: 'x', year: year);

void main() {
  // Las cartas se roban por el final: inicial(es), primera en juego, siguientes…
  List<MoviolaCard> deck(List<int> order) => order.reversed.map(c).toList();

  test('solo vale el hueco que respeta el orden; el mismo año vale a ambos lados', () {
    final p = MoviolaPlayer('Ana')..line.addAll([c(1980), c(2000)]);
    expect(p.fits(c(1990), 1), isTrue);
    expect(p.fits(c(1990), 0), isFalse);
    expect(p.fits(c(1990), 2), isFalse);
    expect(p.fits(c(1980), 0), isTrue);
    expect(p.fits(c(1980), 1), isTrue);
  });

  test('turnos, fichas y victoria', () {
    final g = MoviolaGame(['Ana', 'Luis'], deck([1980, 1990, 2000, 1970, 2010]), target: 2);
    expect(g.place(0), isFalse);
    expect(g.player.line.length, 1);
    g.declineSteal();
    g.claimBonus();
    g.claimBonus();
    expect(g.player.tokens, 3);
    g.next();
    expect(g.player.name, 'Luis');
    expect(g.place(0), isTrue);
    expect(g.over, isTrue);
    expect(g.winner?.name, 'Luis');
  });

  test('en solitario se pierde al tercer fallo', () {
    final g = MoviolaGame(['Ana'], deck([2000, 1990, 1980, 1970, 1960]));
    for (var i = 0; i < 3; i++) {
      expect(g.place(1), isFalse);
      g.next();
    }
    expect(g.over, isTrue);
    expect(g.winner, isNull);
  });

  test('el tráiler anula la ficha por acertar el título', () {
    final g = MoviolaGame(['Ana'], deck([2000, 1990, 1980]));
    g.usedTrailer = true;
    g.place(0);
    expect(g.canClaimBonus, isFalse);
  });

  test('robo: gasta una ficha y se lleva la carta', () {
    final g = MoviolaGame(['Ana', 'Luis'], deck([1980, 2000, 1990, 1970]));
    expect(g.place(0), isFalse);
    expect(g.revealed, isFalse);
    g.next();
    expect(g.player.name, 'Ana');
    final luis = g.players[1];
    expect(g.steal(luis, 0), isTrue);
    expect(luis.line.map((c) => c.year), [1990, 2000]);
    expect(luis.tokens, 1);
    expect(g.revealed, isTrue);
  });

  test('pistas de pago y premio por colocar sin enfocar', () {
    const card = MoviolaCard(imageUrl: 'x', year: 1999, hints: {'director': 'X'});
    final g = MoviolaGame(['Ana'], [c(1970), card, c(1980)]);
    g.buy('director');
    g.buy('cast');
    expect(g.player.tokens, 1);
    expect(g.place(1, blind: true), isTrue);
    expect(g.player.tokens, 2);
  });

  test('lee la carta que manda el servidor', () {
    final card = MoviolaCard.fromJson({
      'image_url': 'u',
      'year': 1999,
      'title': {'es': 'Matrix'},
      'trailer': {'youtube': 'abc', 'start': 20, 'end': 45},
    });
    expect(card.year, 1999);
    expect(card.trailerId, 'abc');
    expect(card.trailerEnd, 45);
  });
}
