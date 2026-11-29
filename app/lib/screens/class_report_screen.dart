import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/marquee.dart';

/// Vista de profesor: quién ha jugado hoy y cómo va la clase esta semana.
class ClassReportScreen extends StatefulWidget {
  final int leagueId;
  final String name;
  const ClassReportScreen({super.key, required this.leagueId, required this.name});

  @override
  State<ClassReportScreen> createState() => _ClassReportScreenState();
}

class _ClassReportScreenState extends State<ClassReportScreen> {
  Map<String, dynamic>? _r;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final r = await AppState.instance.api.leagueClassReport(widget.leagueId);
      if (mounted) setState(() => _r = r);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('class_view'))),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    if (_error != null) return ErrorView(message: tr('error_generic'), onRetry: _load);
    final r = _r;
    if (r == null) return const Center(child: CircularProgressIndicator());
    final members = asMapList(r['members']).where((m) => m['is_owner'] != true).toList()
      ..sort((a, b) {
        final pa = a['played_today'] == true ? 1 : 0, pb = b['played_today'] == true ? 1 : 0;
        if (pa != pb) return pa - pb; // primero los que faltan
        return '${a['alias']}'.toLowerCase().compareTo('${b['alias']}'.toLowerCase());
      });
    final total = members.length;
    final played = members.where((m) => m['played_today'] == true).length;
    final acc = r['avg_accuracy'];
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.name, style: AppFonts.marquee(26, color: AppColors.accent)),
          const SizedBox(height: 10),
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('class_summary', {'p': '$played', 't': '$total'}),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                  value: total == 0 ? 0 : played / total,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: AppColors.surfaceHigh),
              if (acc != null) ...[
                const SizedBox(height: 10),
                Text(tr('class_accuracy', {'a': '$acc'}), style: const TextStyle(color: AppColors.textMuted)),
              ],
            ]),
          ),
          const SizedBox(height: 8),
          Text(tr('class_hint'), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 10),
          for (final m in members)
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderColor: (m['played_today'] == true ? AppColors.success : AppColors.error).withValues(alpha: 0.4),
              child: Row(children: [
                Icon(m['played_today'] == true ? Icons.check_circle_rounded : Icons.schedule_rounded,
                    color: m['played_today'] == true ? AppColors.success : AppColors.textMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${m['alias']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                        m['played_today'] == true
                            ? tr('class_played')
                            : (m['last_played'] == null
                                ? tr('class_never')
                                : tr('class_last', {'d': '${m['last_played']}'})),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(tr('class_days', {'d': '${asInt(m['days_week'])}'}),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (m['accuracy'] != null)
                    Text('${m['accuracy']} %', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ]),
              ]),
            ),
        ],
      ),
    );
  }
}
