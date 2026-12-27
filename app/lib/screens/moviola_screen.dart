import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/ads.dart';
import '../services/api.dart';
import '../services/collection.dart';
import '../services/moviola.dart';
import '../services/sfx.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/poster.dart';
import '../widgets/audio_clip.dart';
import '../widgets/common.dart';
import '../widgets/marquee.dart';
import '../widgets/mascot.dart';
import '../widgets/moviola_widgets.dart';
import '../widgets/trailer.dart';
import '../widgets/unlock_dialog.dart';
import 'moviola_daily_screen.dart';
import 'moviola_room_screen.dart';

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
  String _theme = 'all';
  bool _blurMode = false;
  int _blur = 0; // 2 = muy borroso, 0 = nítido
  MoviolaPlayer? _thief;
  bool _counted = false;
  final Set<String> _unlockedThemes = {'all', 'family'};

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
      // Con publicidad activada, las temáticas se abren viendo un anuncio (una vez por visita).
      if (Ads.available && !_unlockedThemes.contains(_theme)) {
        if (!await Ads.showRewarded()) return;
        _unlockedThemes.add(_theme);
      }
      final rows = await AppState.instance.api.moviolaDeck(_theme);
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
        _counted = false;
        _thief = null;
        _blur = _blurMode ? 2 : 0;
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
        _thief = null;
        _blur = _blurMode ? 2 : 0;
      });

  void _place(int slot) {
    final g = _game!;
    final thief = _thief;
    final ok = thief != null ? g.steal(thief, slot) : g.place(slot, blind: _blur == 2);
    ok ? Sfx.instance.ok() : Sfx.instance.bad();
    setState(() {
      _showTrailer = false;
      _thief = null;
      if (g.revealed) _blur = 0;
    });
    if (g.over) _finished(g);
  }

  /// Ganar una partida cuenta para la colección de personajes; al final, anuncio si está activado.
  Future<void> _finished(MoviolaGame g) async {
    if (_counted) return;
    _counted = true;
    if (g.winner != null && g.target >= 5) {
      await Collection.instance.addWin();
      final chars = await Collection.instance.takeNew();
      if (mounted && chars.isNotEmpty) await showCharactersUnlocked(context, chars);
    }
  }

  Future<void> _seeResult() async {
    setState(() => _showResult = true);
    await Ads.showInterstitial();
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
          const ModeHeader('moviola'),
          MascotSays(pose: MascotPose.point, text: tr('moviola_intro')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const MoviolaDailyScreen())),
                child: Text(tr('moviola_daily'), textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const MoviolaRoomScreen())),
                child: Text(tr('moviola_tv'), textAlign: TextAlign.center),
              ),
            ),
          ]),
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
          SectionTitle(tr('moviola_theme')),
          MoviolaThemePicker(value: _theme, onChanged: (t) => setState(() => _theme = t)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('moviola_blur')),
            subtitle: Text(tr('moviola_blur_sub')),
            value: _blurMode,
            onChanged: (v) => setState(() => _blurMode = v),
          ),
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
    final p = _thief ?? g.player;
    final canPlace = !g.over && (!g.placed || _thief != null);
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
          MoviolaStill(
            url: card.imageUrl,
            blur: _blur,
            onBroken: g.placed ? null : () => _act(g.discardBroken),
          ),
        const SizedBox(height: 4),
        Text(card.attribution, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        const SizedBox(height: 10),
        if (!g.placed) ..._helps(g, card),
        if (g.stealing) ..._stealPanel(g),
        if (g.revealed) ..._reveal(g, card),
        if (canPlace) SectionTitle(tr('moviola_where')),
        MoviolaTimeline(
          line: [for (final c in p.line) (title: Strings.pick(c.title), year: c.year)],
          onSlot: canPlace ? _place : null,
        ),
      ],
    );
  }

  List<Widget> _helps(MoviolaGame g, MoviolaCard card) => [
        for (final h in const ['director', 'cast'])
          if (g.boughtHints.contains(h))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('${tr('moviola_hint_$h')}: ${card.hints[h]}'),
            ),
        if (g.boughtHints.contains('audio')) AudioClip(key: ValueKey(card.hints['audio']), url: card.hints['audio']!),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (_blur > 0) ActionChip(label: Text(tr('moviola_focus')), onPressed: () => setState(() => _blur--)),
          if (card.trailerId != null && !_showTrailer)
            ActionChip(
              label: Text(tr('moviola_trailer')),
              onPressed: () => setState(() {
                g.usedTrailer = true;
                _showTrailer = true;
              }),
            ),
          for (final h in const ['director', 'cast', 'audio'])
            if (g.canBuy(h))
              ActionChip(label: Text('${tr('moviola_hint_$h')} (1 🎟️)'), onPressed: () => setState(() => g.buy(h))),
          if (g.canSkip) ActionChip(label: Text(tr('moviola_skip')), onPressed: () => _act(g.skip)),
        ]),
        const SizedBox(height: 14),
      ];

  /// Fallo en grupo: la carta sigue tapada hasta que alguien la robe o se renuncie.
  List<Widget> _stealPanel(MoviolaGame g) => [
        GlassCard(
          borderColor: AppColors.error,
          child: Column(children: [
            Text(tr('moviola_steal'), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final t in g.thieves)
                ChoiceChip(
                  label: Text(t.name),
                  selected: _thief == t,
                  onSelected: (_) => setState(() => _thief = t),
                ),
            ]),
            TextButton(
              onPressed: () => setState(() {
                g.declineSteal();
                _thief = null;
                _blur = 0;
              }),
              child: Text(tr('moviola_no_steal')),
            ),
          ]),
        ),
        const SizedBox(height: 10),
      ];

  List<Widget> _reveal(MoviolaGame g, MoviolaCard card) => [
        MoviolaReveal(title: Strings.pick(card.title), year: card.year, correct: g.lastCorrect),
        if (g.canClaimBonus)
          TextButton(onPressed: () => setState(g.claimBonus), child: Text(tr('moviola_bonus'))),
        FilledButton(
          onPressed: g.over ? _seeResult : () => _act(g.next),
          child: Text(tr(g.over ? 'see_result' : 'moviola_next')),
        ),
        const SizedBox(height: 14),
      ];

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
