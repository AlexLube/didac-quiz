import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/api.dart';
import '../services/moviola.dart';
import '../services/sfx.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/marquee.dart';
import '../widgets/mascot.dart';
import '../widgets/trailer.dart';

/// «La moviola»: ordenar fotogramas por año, en solitario o pasando el móvil.
class MoviolaScreen extends StatefulWidget {
  const MoviolaScreen({super.key});

  @override
  State<MoviolaScreen> createState() => _MoviolaScreenState();
}

class _MoviolaScreenState extends State<MoviolaScreen> {
  static const _maxPlayers = 6;

  final _names = [TextEditingController()];
  int _target = 10;
  bool _loading = false;
  bool _showTrailer = false;
  bool _showResult = false;
  MoviolaGame? _game;

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _loading = true);
    try {
      final rows = await AppState.instance.api.moviolaDeck();
      final names = [
        for (var i = 0; i < _names.length; i++)
          _names[i].text.trim().isEmpty ? tr('moviola_player', {'n': '${i + 1}'}) : _names[i].text.trim(),
      ];
      final deck = rows.map(MoviolaCard.fromJson).toList();
      if (!mounted) return;
      if (deck.length < names.length + _target) {
        showSnack(context, tr('moviola_few_cards'));
        return;
      }
      setState(() {
        _game = MoviolaGame(names, deck, target: _target);
        _showTrailer = false;
        _showResult = false;
      });
    } catch (e) {
      if (mounted) showSnack(context, e is ApiError ? e.message : tr('error_generic'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _act(VoidCallback action) => setState(() {
        action();
        _showTrailer = false;
      });

  void _place(int slot) {
    final ok = _game!.place(slot);
    ok ? Sfx.instance.ok() : Sfx.instance.bad();
    setState(() => _showTrailer = false);
  }

  @override
  Widget build(BuildContext context) {
    final g = _game;
    return Scaffold(
      appBar: AppBar(title: Text(tr('moviola_title'))),
      body: SafeArea(child: g == null ? _setup() : (g.over && (_showResult || !g.placed) ? _result(g) : _turn(g))),
    );
  }

  Widget _setup() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MascotSays(pose: MascotPose.point, text: tr('moviola_intro')),
          const SizedBox(height: 16),
          for (var i = 0; i < _names.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _names[i],
                maxLength: 16,
                decoration: InputDecoration(counterText: '', hintText: tr('moviola_player', {'n': '${i + 1}'})),
              ),
            ),
          Row(children: [
            if (_names.length < _maxPlayers)
              TextButton.icon(
                onPressed: () => setState(() => _names.add(TextEditingController())),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(tr('moviola_add')),
              ),
            const Spacer(),
            if (_names.length > 1)
              TextButton(
                onPressed: () {
                  final c = _names.removeLast();
                  setState(() {});
                  WidgetsBinding.instance.addPostFrameCallback((_) => c.dispose());
                },
                child: Text(tr('moviola_remove')),
              ),
          ]),
          const SizedBox(height: 8),
          SectionTitle(tr('moviola_target')),
          SegmentedButton<int>(
            segments: [for (final n in const [5, 7, 10]) ButtonSegment(value: n, label: Text('$n'))],
            selected: {_target},
            onSelectionChanged: (s) => setState(() => _target = s.first),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _loading ? null : _start, child: Text(tr(_loading ? 'loading' : 'play'))),
        ],
      );

  Widget _turn(MoviolaGame g) {
    final card = g.current!;
    final p = g.player;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          Expanded(child: Text(p.name.toUpperCase(), style: AppFonts.marquee(28, color: AppColors.accent))),
          Text(
            '🎬 ${p.line.length}/${g.target}   🎟️ ${p.tokens}${g.solo ? '   ❤️ ${p.lives}' : ''}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ]),
        const SizedBox(height: 12),
        if (_showTrailer && card.trailerId != null && !g.placed)
          TrailerClip(
            key: ValueKey(card.trailerId),
            videoId: card.trailerId!,
            startS: card.trailerStart,
            endS: card.trailerEnd,
          )
        else
          _still(g, card),
        const SizedBox(height: 4),
        Text(card.attribution, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        const SizedBox(height: 10),
        if (!g.placed) ...[
          Row(children: [
            if (card.trailerId != null && !_showTrailer)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    g.usedTrailer = true;
                    _showTrailer = true;
                  }),
                  child: Text(tr('moviola_trailer'), textAlign: TextAlign.center),
                ),
              ),
            if (card.trailerId != null && !_showTrailer) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: g.canSkip ? () => _act(g.skip) : null,
                child: Text(tr('moviola_skip'), textAlign: TextAlign.center),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          SectionTitle(tr('moviola_where')),
        ] else ...[
          GlassCard(
            borderColor: g.lastCorrect! ? AppColors.success : AppColors.error,
            child: Column(children: [
              Text(tr(g.lastCorrect! ? 'moviola_right' : 'moviola_wrong'),
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: g.lastCorrect! ? AppColors.success : AppColors.error)),
              const SizedBox(height: 6),
              Text('${Strings.pick(card.title)} (${card.year})',
                  textAlign: TextAlign.center, style: AppFonts.marquee(26)),
            ]),
          ),
          if (g.canClaimBonus)
            TextButton(onPressed: () => setState(g.claimBonus), child: Text(tr('moviola_bonus'))),
          FilledButton(
            onPressed: g.over ? () => setState(() => _showResult = true) : () => _act(g.next),
            child: Text(tr(g.over ? 'see_result' : 'moviola_next')),
          ),
          const SizedBox(height: 14),
        ],
        ..._timeline(g),
      ],
    );
  }

  Widget _still(MoviolaGame g, MoviolaCard card) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.network(
            card.imageUrl,
            key: ValueKey(card.imageUrl),
            fit: BoxFit.cover,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : const Center(child: CircularProgressIndicator()),
            errorBuilder: (_, __, ___) => Center(
              child: TextButton(
                onPressed: g.placed ? null : () => _act(g.discardBroken),
                child: Text(tr('moviola_broken')),
              ),
            ),
          ),
        ),
      );

  /// La línea del jugador, de más antigua a más reciente, con los huecos para colocar.
  List<Widget> _timeline(MoviolaGame g) {
    final line = g.player.line;
    Widget slot(int i) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton.icon(
            onPressed: () => _place(i),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(i == 0
                ? tr('moviola_before', {'y': '${line.first.year}'})
                : i == line.length
                    ? tr('moviola_after', {'y': '${line.last.year}'})
                    : tr('moviola_between', {'a': '${line[i - 1].year}', 'b': '${line[i].year}'})),
          ),
        );
    return [
      for (var i = 0; i <= line.length; i++) ...[
        // Entre dos cartas del mismo año no hace falta hueco: ya valen los de los lados.
        if (!g.placed && !g.over && (i == 0 || i == line.length || line[i - 1].year != line[i].year)) slot(i),
        if (i < line.length)
          Card(
            child: ListTile(
              leading: Text('${line[i].year}', style: AppFonts.marquee(24, color: AppColors.accent)),
              title: Text(Strings.pick(line[i].title)),
            ),
          ),
      ],
    ];
  }

  Widget _result(MoviolaGame g) {
    final ranking = [...g.players]..sort((a, b) => b.line.length - a.line.length);
    final won = g.winner != null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: Mascot(pose: won ? MascotPose.trophy : MascotPose.sad, size: 140)),
        const SizedBox(height: 12),
        Text(
          won ? tr('moviola_winner', {'r': g.winner!.name}) : tr('moviola_end'),
          textAlign: TextAlign.center,
          style: AppFonts.marquee(32, color: AppColors.accent),
        ),
        const SizedBox(height: 16),
        for (final p in ranking)
          Card(child: ListTile(title: Text(p.name), trailing: Text('🎬 ${p.line.length}'))),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => setState(() => _game = null), child: Text(tr('moviola_again'))),
      ],
    );
  }
}
