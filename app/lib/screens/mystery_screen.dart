import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../models.dart';
import '../services/api.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/poster.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/marquee.dart';

/// Segundo juego diario: «Película misteriosa». Cada fallo abre una pista más.
class MysteryScreen extends StatefulWidget {
  const MysteryScreen({super.key});

  @override
  State<MysteryScreen> createState() => _MysteryScreenState();
}

class _MysteryScreenState extends State<MysteryScreen> {
  Map<String, dynamic>? _s;
  Object? _error;
  bool _busy = false;
  final _ctl = TextEditingController();
  List<String> _suggestions = [];
  int _searchSeq = 0;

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
      final s = await AppState.instance.api.mysteryToday();
      if (mounted) setState(() => _s = s);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _search(String q) async {
    final seq = ++_searchSeq;
    if (q.trim().length < 2) {
      setState(() => _suggestions = []);
      return;
    }
    try {
      final r = await AppState.instance.api.mysterySearch(q);
      if (mounted && seq == _searchSeq) setState(() => _suggestions = r);
    } catch (_) {}
  }

  Future<void> _guess(String title) async {
    if (_busy || title.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      final s = await AppState.instance.api.mysteryGuess(title.trim());
      if (!mounted) return;
      setState(() {
        _s = s;
        _ctl.clear();
        _suggestions = [];
      });
    } catch (e) {
      if (mounted) showSnack(context, e is ApiError ? e.message : tr('error_generic'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _share(Map<String, dynamic> s) {
    final total = asInt(s['max_attempts']);
    final guesses = (s['guesses'] as List?)?.length ?? 0;
    final solved = s['solved'] == true;
    final row = List.generate(guesses, (i) => solved && i == guesses - 1 ? '🟩' : '🟥').join();
    final text = tr('mystery_share', {
      'r': solved ? '$guesses/$total' : 'X/$total',
      'row': row,
    });
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('mystery_title'))),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    if (_error != null) {
      return Center(child: TextButton(onPressed: () {
        setState(() => _error = null);
        _load();
      }, child: Text(tr('retry'))));
    }
    final s = _s;
    if (s == null) return const Center(child: CircularProgressIndicator());
    if (s['available'] != true) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Mascot(pose: MascotPose.peek, size: 120), const SizedBox(height: 10), Text(tr('mystery_none'), textAlign: TextAlign.center)])));
    }
    final clues = (s['clues'] as List).cast<dynamic>();
    final total = asInt(s['clues_total']);
    final finished = s['finished'] == true;
    final solved = s['solved'] == true;
    final guesses = ((s['guesses'] as List?) ?? const []).cast<String>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ModeHeader('misteriosa'),
        MascotSays(
          pose: finished ? (solved ? MascotPose.trophy : MascotPose.sad) : MascotPose.torch,
          text: finished
              ? (solved ? tr('mystery_won', {'n': '${guesses.length}'}) : tr('mystery_lost'))
              : tr('mystery_intro'),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < total; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: i < clues.length ? 0.07 : 0.02),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: i < clues.length ? AppColors.accent.withValues(alpha: 0.35) : AppColors.border),
            ),
            child: Text(i < clues.length ? Strings.pick(clues[i]) : '🔒  ${tr('mystery_locked')}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: i < clues.length ? AppColors.text : AppColors.textMuted)),
          ),
        const SizedBox(height: 8),
        if (guesses.isNotEmpty)
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (var i = 0; i < guesses.length; i++)
              Chip(
                label: Text(guesses[i]),
                avatar: Icon(solved && i == guesses.length - 1 ? Icons.check_circle : Icons.close,
                    size: 16, color: solved && i == guesses.length - 1 ? AppColors.success : AppColors.error),
              ),
          ]),
        const SizedBox(height: 12),
        if (!finished) ...[
          TextField(
            controller: _ctl,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(hintText: tr('mystery_hint')),
            onChanged: _search,
            onSubmitted: _guess,
          ),
          for (final t in _suggestions)
            ListTile(dense: true, title: Text(t), onTap: () => _guess(t)),
          const SizedBox(height: 8),
          FilledButton(onPressed: _busy ? null : () => _guess(_ctl.text), child: Text(tr('mystery_guess'))),
        ] else ...[
          GlassCard(
            child: Text(Strings.pick(s['answer']),
                textAlign: TextAlign.center,
                style: AppFonts.marquee(30, color: AppColors.accent)),
          ),
          if (s['explanation'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(Strings.pick(s['explanation']), style: const TextStyle(color: AppColors.textMuted, height: 1.4)),
            ),
          if (s['guide'] != null && asMap(s['guide'])['url'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse('${asMap(s['guide'])['url']}'), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.school_rounded, size: 18),
                label: Text(tr('guide_button')),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: () => _share(s), icon: const Icon(Icons.share_rounded), label: Text(tr('share'))),
        ],
      ],
    );
  }
}
