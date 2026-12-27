import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../models.dart';
import '../services/ads.dart';
import '../services/api.dart';
import '../services/sfx.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/poster.dart';
import '../widgets/common.dart';
import '../widgets/marquee.dart';
import '../widgets/mascot.dart';
import '../widgets/moviola_widgets.dart';

/// Diez fotogramas iguales para todos; los años los guarda el servidor.
class MoviolaDailyScreen extends StatefulWidget {
  const MoviolaDailyScreen({super.key});

  @override
  State<MoviolaDailyScreen> createState() => _MoviolaDailyScreenState();
}

class _MoviolaDailyScreenState extends State<MoviolaDailyScreen> {
  Map<String, dynamic>? _s;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final s = await AppState.instance.api.moviolaDaily();
      if (mounted) setState(() => _s = s);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _place(int slot) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final done = (_s!['results'] as List).length;
      final s = await AppState.instance.api.moviolaDailyPlace(done, slot);
      s['correct'] == true ? Sfx.instance.ok() : Sfx.instance.bad();
      if (!mounted) return;
      setState(() => _s = s);
      if (s['finished'] == true) await Ads.showInterstitial();
    } catch (e) {
      if (mounted) {
        showSnack(context, e is ApiError ? e.message : tr('error_generic'));
        await _load();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('moviola_daily'))),
        body: SafeArea(child: _body()),
      );

  Widget _body() {
    if (_error != null) {
      return Center(child: TextButton(onPressed: _load, child: Text(tr('retry'))));
    }
    final s = _s;
    if (s == null) return const Center(child: CircularProgressIndicator());
    if (s['available'] != true) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('moviola_daily_none'))));
    }
    final results = [for (final r in s['results'] as List) r == true];
    final score = results.where((r) => r).length;
    final row = results.map((r) => r ? '🟩' : '🟥').join();
    final finished = s['finished'] == true;
    final line = [
      for (final m in asMapList(s['line'])) (title: Strings.pick(m['title']), year: asInt(m['year'])),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ModeHeader('diaria'),
        MascotSays(pose: MascotPose.point, text: tr('moviola_daily_intro')),
        const SizedBox(height: 10),
        Text(row, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 10),
        if (!finished) ...[
          MoviolaStill(url: '${asMap(s['current'])['image_url']}'),
          Text('${asMap(s['current'])['attribution']}',
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          SectionTitle(tr('moviola_where')),
          if (_busy) const LinearProgressIndicator(),
        ] else ...[
          Text(tr('moviola_score', {'n': '$score'}),
              textAlign: TextAlign.center, style: AppFonts.marquee(40, color: AppColors.accent)),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => SharePlus.instance.share(ShareParams(
                text: tr('moviola_share', {'d': '${s['date']}', 'n': '$score', 'row': row}))),
            icon: const Icon(Icons.share_rounded),
            label: Text(tr('share')),
          ),
          const SizedBox(height: 12),
          SectionTitle(tr('moviola_ranking')),
          for (final r in asMapList(s['ranking']))
            Card(
              child: ListTile(
                title: Text('${r['alias']}',
                    style: TextStyle(color: r['me'] == true ? AppColors.accent : AppColors.text)),
                trailing: Text('${r['score']}/10 · ${(asInt(r['ms']) / 1000).round()} s'),
              ),
            ),
        ],
        MoviolaTimeline(line: line, onSlot: finished ? null : _place),
      ],
    );
  }
}
