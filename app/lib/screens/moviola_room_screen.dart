import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../services/api.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/poster.dart';
import '../widgets/common.dart';
import '../widgets/marquee.dart';
import '../widgets/mascot.dart';
import '../widgets/moviola_widgets.dart';

/// Modo tele: una pantalla muestra el fotograma y cada móvil responde en su línea.
class MoviolaRoomScreen extends StatefulWidget {
  const MoviolaRoomScreen({super.key});

  @override
  State<MoviolaRoomScreen> createState() => _MoviolaRoomScreenState();
}

class _MoviolaRoomScreenState extends State<MoviolaRoomScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  Map<String, dynamic>? _s;
  String _theme = 'all';
  Timer? _poll;
  bool _busy = false;
  bool _polling = false;

  @override
  void dispose() {
    _poll?.cancel();
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  /// Ejecuta una acción del usuario y guarda el estado que devuelve el servidor.
  Future<void> _run(Future<Map<String, dynamic>> Function() call) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final s = await call();
      if (!mounted) return;
      setState(() => _s = s);
      _poll ??= Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
    } catch (e) {
      if (mounted) showSnack(context, e is ApiError ? e.message : tr('error_generic'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() async {
    if (_busy || _polling || _s == null) return;
    _polling = true;
    try {
      final s = await AppState.instance.api.roomState('${_s!['code']}');
      // Si el usuario está enviando algo, manda su respuesta.
      if (mounted && !_busy) setState(() => _s = s);
    } catch (_) {
    } finally {
      _polling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return Scaffold(
      appBar: AppBar(title: Text(tr('moviola_tv'))),
      body: SafeArea(child: s == null ? _lobby() : (s['host'] == true ? _screen(s) : _phone(s))),
    );
  }

  Widget _lobby() {
    final api = AppState.instance.api;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ModeHeader('tele'),
        MascotSays(pose: MascotPose.point, text: tr('moviola_room_intro')),
        const SizedBox(height: 16),
        TextField(
          controller: _code,
          maxLength: 4,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(counterText: '', hintText: tr('moviola_room_code')),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _name,
          maxLength: 16,
          decoration: InputDecoration(counterText: '', hintText: tr('moviola_room_name')),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _busy ? null : () => _run(() => api.roomJoin(_code.text, _name.text)),
          child: Text(tr('moviola_room_join')),
        ),
        const SizedBox(height: 24),
        SectionTitle(tr('moviola_theme')),
        MoviolaThemePicker(value: _theme, onChanged: (t) => setState(() => _theme = t)),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy ? null : () => _run(() => api.roomCreate(_theme, 7)),
          child: Text(tr('moviola_room_create')),
        ),
      ],
    );
  }

  Widget _screen(Map<String, dynamic> s) {
    final card = s['card'] == null ? null : asMap(s['card']);
    final over = s['over'] == true;
    final revealed = s['revealed'] == true;
    final round = asInt(s['round']);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${s['code']}', textAlign: TextAlign.center, style: AppFonts.marquee(56, color: AppColors.accent)),
        if (card != null) ...[
          MoviolaStill(url: '${card['image_url']}'),
          Text('${card['attribution']}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          if (revealed) MoviolaReveal(title: Strings.pick(card['title']), year: asInt(card['year'])),
        ],
        const SizedBox(height: 10),
        if (!over)
          FilledButton(
            onPressed: _busy ? null : () => _run(() => AppState.instance.api.roomAdvance('${s['code']}')),
            child: Text(tr(round == 0
                ? 'moviola_room_start'
                : (revealed ? 'moviola_next' : 'moviola_room_reveal'))),
          )
        else
          Text(tr('moviola_end'), textAlign: TextAlign.center, style: AppFonts.marquee(32)),
        const SizedBox(height: 10),
        ..._players(s),
      ],
    );
  }

  List<Widget> _players(Map<String, dynamic> s) => [
        for (final p in asMapList(s['players']))
          Card(
            child: ListTile(
              leading: Icon(
                s['revealed'] == true
                    ? (p['correct'] == true ? Icons.check_circle : Icons.cancel)
                    : (p['answered'] == true ? Icons.how_to_reg : Icons.hourglass_empty),
                color: s['revealed'] == true
                    ? (p['correct'] == true ? AppColors.success : AppColors.error)
                    : AppColors.textMuted,
              ),
              title: Text('${p['name']}'),
              trailing: Text('🎬 ${p['cards']}/${s['target']}'),
            ),
          ),
      ];

  Widget _phone(Map<String, dynamic> s) {
    final me = asMap(s['me']);
    final round = asInt(s['round']);
    final revealed = s['revealed'] == true;
    final over = s['over'] == true;
    final card = s['card'] == null ? null : asMap(s['card']);
    final canPlace = round > 0 && !revealed && !over;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${me['name']}'.toUpperCase(), style: AppFonts.marquee(30, color: AppColors.accent)),
        if (round == 0) Text(tr('moviola_room_wait')),
        if (revealed && card != null)
          MoviolaReveal(
              title: Strings.pick(card['title']), year: asInt(card['year']), correct: me['correct'] == true),
        if (canPlace && me['answered'] == true) Text(tr('moviola_room_sent')),
        if (canPlace) SectionTitle(tr('moviola_where')),
        MoviolaTimeline(
          line: [for (final m in asMapList(me['line'])) (title: Strings.pick(m['title']), year: asInt(m['year']))],
          onSlot: canPlace
              ? (slot) => _run(() => AppState.instance.api.roomAnswer('${s['code']}', round, slot))
              : null,
        ),
        if (over) ...[const SizedBox(height: 12), Text(tr('moviola_end'), style: AppFonts.marquee(30)), ..._players(s)],
      ],
    );
  }
}
