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

/// Duelos directos: se retan dos jugadores sobre el reto de hoy.
class DuelsScreen extends StatefulWidget {
  const DuelsScreen({super.key});

  @override
  State<DuelsScreen> createState() => _DuelsScreenState();
}

class _DuelsScreenState extends State<DuelsScreen> {
  List<Map<String, dynamic>>? _duels;
  Object? _error;
  bool _busy = false;
  final _ctl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await AppState.instance.api.myDuels();
      if (mounted) setState(() => _duels = d);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _send() async {
    final alias = _ctl.text.trim();
    if (alias.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      await AppState.instance.api.createDuel(alias);
      _ctl.clear();
      if (mounted) showSnack(context, tr('duel_sent'));
      await _load();
    } on ApiError catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, tr('error_generic'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _decline(int id) async {
    try {
      await AppState.instance.api.declineDuel(id);
    } catch (_) {}
    await _load();
  }

  String _status(Map<String, dynamic> d) {
    final a = '${d['my_points']}', b = '${d['rival_points']}';
    switch (d['result']) {
      case 'won':
        return tr('duel_won', {'a': a, 'b': b});
      case 'lost':
        return tr('duel_lost', {'a': a, 'b': b});
      case 'tie':
        return tr('duel_tie', {'a': a, 'b': b});
      case 'expired':
        return tr('duel_expired');
      default:
        return d['my_done'] == true ? tr('duel_wait_rival') : tr('duel_play_now');
    }
  }

  Color _color(String? r) => switch (r) {
        'won' => AppColors.success,
        'lost' => AppColors.error,
        'tie' => AppColors.accent,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('duels_title'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ModeHeader('duelos'),
            MascotSays(pose: MascotPose.doorman, text: tr('duel_intro')),
            const SizedBox(height: 14),
            TextField(
              controller: _ctl,
              enabled: !_busy,
              textInputAction: TextInputAction.send,
              decoration: InputDecoration(hintText: tr('duel_alias_hint')),
              onSubmitted: (_) => _send(),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
                onPressed: _busy ? null : _send,
                icon: const Icon(Icons.sports_mma_rounded),
                label: Text(tr('duel_send'))),
            const SizedBox(height: 18),
            if (_error != null)
              TextButton(
                  onPressed: () {
                    setState(() => _error = null);
                    _load();
                  },
                  child: Text(tr('retry')))
            else if (_duels == null)
              const Center(child: CircularProgressIndicator())
            else if (_duels!.isEmpty)
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    const Mascot(pose: MascotPose.peek, size: 110),
                    const SizedBox(height: 8),
                    Text(tr('duel_empty'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
                  ]))
            else
              for (final d in _duels!)
                GlassCard(
                  borderColor: _color(d['result'] as String?).withValues(alpha: 0.5),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                            d['incoming'] == true
                                ? tr('duel_incoming', {'r': '${d['rival']}'})
                                : tr('duel_vs', {'r': '${d['rival']}'}),
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(_status(d), style: TextStyle(color: _color(d['result'] as String?), fontWeight: FontWeight.w600)),
                        Text('${d['date']}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ]),
                    ),
                    if (d['incoming'] == true && d['result'] == 'pending' && d['my_done'] != true)
                      TextButton(onPressed: () => _decline(asInt(d['id'])), child: Text(tr('duel_decline'))),
                  ]),
                ),
          ],
        ),
      ),
    );
  }
}
