import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_state.dart';
import '../models.dart';
import '../share_text.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../data/characters.dart';
import '../services/achievements.dart';
import '../services/collection.dart';
import '../services/levels.dart';
import '../services/reminders.dart';
import '../widgets/logo.dart';
import '../widgets/mascot.dart';
import '../widgets/marquee.dart';
import '../widgets/season.dart';
import '../widgets/unlock_dialog.dart';
import 'achievements_screen.dart';
import 'auth_screens.dart';
import 'collection_screen.dart';
import 'duels_screen.dart';
import 'moviola_screen.dart';
import 'mystery_screen.dart';
import 'play_screen.dart';
import 'profile_screen.dart';
import 'rankings_screen.dart';
import 'result_screen.dart';
import 'solutions_screen.dart';

/// Celebra los personajes desbloqueados desde la última vez.
Future<void> celebrateCharacters(BuildContext context) async {
  final chars = await Collection.instance.takeNew();
  if (context.mounted && chars.isNotEmpty) await showCharactersUnlocked(context, chars);
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _celebrateNew();
    Reminders.instance.refresh();
  }

  /// Avisa de los logros conseguidos desde la última visita (también los ganados en la web).
  Future<void> _celebrateNew() async {
    final fresh = await Achievements.instance.takeNew();
    if (mounted && fresh.isNotEmpty) await showAchievementsUnlocked(context, fresh);
    await _celebrateCharacters();
  }

  Future<void> _celebrateCharacters() async {
    if (mounted) await celebrateCharacters(context);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayTab(
        onOpenRankings: () => setState(() => _tab = 1),
        onOpenAchievements: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
            body: const AchievementsScreen(),
          ),
        )),
      ),
      const RankingsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: SafeArea(bottom: false, child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: _CinemaNavBar(
        index: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          (Icons.local_movies_rounded, tr('tab_today')),
          (Icons.leaderboard_rounded, tr('tab_rankings')),
          (Icons.person_rounded, tr('tab_profile')),
        ],
      ),
    );
  }
}

/// Barra inferior flotante de cristal con indicador dorado.
class _CinemaNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, String)> items;
  const _CinemaNavBar({required this.index, required this.onTap, required this.items});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: items[i].$2,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: i == index ? AppColors.goldGradient : null,
                          boxShadow: i == index
                              ? [BoxShadow(color: AppColors.accent.withValues(alpha: 0.35), blurRadius: 14)]
                              : null,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(items[i].$1,
                                size: 22, color: i == index ? const Color(0xFF241705) : AppColors.textMuted),
                            const SizedBox(height: 2),
                            ExcludeSemantics(
                              child: Text(items[i].$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: i == index ? const Color(0xFF241705) : AppColors.textMuted)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TodayTab extends StatefulWidget {
  final VoidCallback onOpenRankings;
  final VoidCallback onOpenAchievements;
  const TodayTab({super.key, required this.onOpenRankings, required this.onOpenAchievements});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  TodayInfo? _today;
  Map<String, dynamic>? _special;
  Object? _error;
  bool _loading = true;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _load();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final t = _today;
      final nowUtc = DateTime.now().toUtc();
      if (t != null && DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day).isAfter(t.date)) {
        _load();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final t = await AppState.instance.api.today();
      _loadSpecial();
      if (t.profile != null) AppState.instance.setProfile(t.profile!);
      if (mounted) setState(() => _today = t);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Fecha especial de hoy o la próxima de los 21 días siguientes.
  Future<void> _loadSpecial() async {
    try {
      final rows = asMapList(await Supabase.instance.client.from('special_dates').select());
      final now = DateTime.now();
      Map<String, dynamic>? best;
      for (var d = 0; d <= 21 && best == null; d++) {
        final day = now.add(Duration(days: d));
        final key = '${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
        final hit = rows.where((r) => r['date_key'] == key).firstOrNull;
        if (hit != null) best = {...hit, '_today': d == 0, '_in': d};
      }
      if (mounted) setState(() => _special = best);
    } catch (_) {}
  }

  Future<void> _play() async {
    final t = _today!;
    if (t.status == 'finished') {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ResultScreen(onOpenRankings: widget.onOpenRankings),
      ));
    } else {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PlayScreen(jokersLeft: t.jokersLeft, onOpenRankings: widget.onOpenRankings),
      ));
    }
    _load();
    await Achievements.instance.load();
    if (mounted) await celebrateCharacters(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _today == null) return const Center(child: CircularProgressIndicator());
    if (_error != null && _today == null) {
      return ErrorView(message: tr('error_generic'), onRetry: _load);
    }
    final t = _today!;
    final state = AppState.instance;
    final profile = state.profile;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 110),
        children: [
          Row(
            children: [
              const Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: DidacLogo())),
              const SizedBox(width: 10),
              if (profile != null) _StreakChip(profile.streakCurrent, freezes: profile.streakFreezes),
              const SizedBox(width: 10),
              const _AvatarBadge(),
            ],
          ),
          const SizedBox(height: 16),
          _MascotCard(today: t, streak: profile?.streakCurrent ?? 0),
          const SizedBox(height: 14),
          _ChallengeCard(today: t, onPlay: t.available ? _play : null),
          const SizedBox(height: 14),
          if (_special != null) ...[
            _SpecialBanner(_special!),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.contrast_rounded,
                  value: '${t.jokersLeft}/3',
                  label: tr('jokers_left'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.schedule_rounded,
                  value: formatCountdown(untilNextChallenge()),
                  label: tr('new_challenge_in', {'t': ''}).trim(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionTitle(tr('tab_achievements'),
              trailing: TextButton(onPressed: widget.onOpenAchievements, child: Text(tr('see_all')))),
          _AchievementsStrip(onTap: widget.onOpenAchievements),
          const SizedBox(height: 14),
          if (state.isGuest)
            GlassCard(
              borderColor: AppColors.accent.withValues(alpha: 0.45),
              onTap: () async {
                await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountScreen()));
                _load();
              },
              child: Row(children: [
                const Icon(Icons.person_add_alt_1_rounded, color: AppColors.accent),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(tr('guest_banner'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, height: 1.3))),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ]),
            ),
          const SizedBox(height: 10),
          const SizedBox(height: 8),
          SectionTitle(tr('billboard')),
          SizedBox(
            height: 130,
            width: double.infinity,
            child: _ModeTile(
              title: tr('tile_moviola'),
              subtitle: tr('tile_moviola_sub'),
              pose: MascotPose.point,
              colors: const [Color(0xFF1F6F6A), Color(0xFF0B2624)],
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MoviolaScreen())),
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.98,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              _ModeTile(
                title: tr('tile_mystery'),
                subtitle: tr('tile_mystery_sub'),
                pose: MascotPose.torch,
                colors: const [Color(0xFF6A3590), Color(0xFF2B1238)],
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MysteryScreen())),
              ),
              _ModeTile(
                title: tr('tile_duels'),
                subtitle: tr('tile_duels_sub'),
                pose: MascotPose.doorman,
                colors: const [Color(0xFFA8432A), Color(0xFF3B170D)],
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DuelsScreen())),
              ),
              _ModeTile(
                title: tr('tile_collection'),
                subtitle: tr('tile_collection_sub',
                    {'n': Collection.unlocked().length, 't': cineCharacters.length}),
                pose: MascotPose.ticket,
                colors: const [Color(0xFF1F6B5C), Color(0xFF0C2B26)],
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CollectionScreen())),
              ),
              _ModeTile(
                title: tr('tile_solutions'),
                subtitle: tr('tile_solutions_sub'),
                pose: MascotPose.reading,
                colors: const [Color(0xFF8A6A22), Color(0xFF33260D)],
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SolutionsScreen())),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mini-cartel de un modo de juego en la cartelera de la pantalla Hoy.
class _ModeTile extends StatelessWidget {
  final String title, subtitle;
  final MascotPose pose;
  final List<Color> colors;
  final VoidCallback onTap;
  const _ModeTile(
      {required this.title, required this.subtitle, required this.pose, required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: '$title. $subtitle',
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
            border: Border.all(color: AppColors.text.withValues(alpha: 0.35), width: 1.4),
            boxShadow: [BoxShadow(color: colors.first.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              children: [
                Positioned(
                  right: -6,
                  top: 4,
                  child: ExcludeSemantics(child: Mascot(pose: pose, size: 96, animate: false)),
                ),
                Positioned(
                  left: 14,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title.toUpperCase(),
                          maxLines: 2,
                          style: AppFonts.marquee(24, spacing: 1)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          maxLines: 2,
                          style: TextStyle(fontSize: 11.5, height: 1.2, color: AppColors.text.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cartel del reto de hoy, enmarcado con bombillas de marquesina.
class _ChallengeCard extends StatelessWidget {
  final TodayInfo today;
  final VoidCallback? onPlay;
  const _ChallengeCard({required this.today, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final title = today.title == null ? tr('today_challenge') : Strings.pick(today.title);
    final d = today.date;
    final buttonLabel = switch (today.status) {
      'in_progress' => tr('continue'),
      'finished' => tr('see_result'),
      _ => tr('play'),
    };
    final tag = today.available && today.kind != 'general'
        ? (today.kind == 'special' ? tr('special_day') : tr('spotlight_day'))
        : tr('now_showing');
    return MarqueeFrame(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: const Color(0xFF0B0910),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: SeasonTheme.current.tag,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(tag.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10.5, letterSpacing: 1.4)),
                ),
                const Spacer(),
                Text(
                  '${d.day.toString().padLeft(2, '0')}·${d.month.toString().padLeft(2, '0')}·${d.year}',
                  style: AppFonts.marquee(20, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GoldText(title.toUpperCase(), style: AppFonts.marquee(44, spacing: 1.2)),
            const SizedBox(height: 10),
            if (!today.available)
              Text(tr('no_challenge'), style: const TextStyle(color: AppColors.textMuted))
            else ...[
              Wrap(spacing: 8, runSpacing: 8, children: [
                _Pill(Icons.quiz_rounded, tr('ten_questions')),
                _Pill(Icons.workspace_premium_rounded,
                    tr('up_to_points', {'max': today.maxPoints > 0 ? today.maxPoints : (today.game?.maxPoints ?? 18)})),
                _Pill(Icons.movie_filter_rounded, tr('with_media')),
              ]),
              if (today.game != null && today.status == 'finished') ...[
                const SizedBox(height: 16),
                Row(children: [
                  const Icon(Icons.stars_rounded, color: AppColors.gold, size: 26),
                  const SizedBox(width: 8),
                  Text(tr('points_of', {'p': today.game!.totalPoints, 'max': today.game!.maxPoints}),
                      style: AppFonts.marquee(30)),
                ]),
              ],
              const SizedBox(height: 18),
              GlowButton(
                icon: today.status == 'finished' ? Icons.bar_chart_rounded : Icons.play_arrow_rounded,
                label: buttonLabel,
                onPressed: onPlay,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Pill(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: AppColors.accent),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _StreakChip extends StatelessWidget {
  final int streak;
  final int freezes;
  const _StreakChip(this.streak, {this.freezes = 0});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: streak > 0 ? AppColors.curtainGradient : null,
        color: streak > 0 ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: streak > 0 ? [BoxShadow(color: AppColors.curtain.withValues(alpha: 0.4), blurRadius: 14)] : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department_rounded, color: AppColors.gold, size: 20),
          const SizedBox(width: 4),
          Text('$streak', style: AppFonts.marquee(24)),
          if (freezes > 0) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: tr('streak_freeze_hint'),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.ac_unit_rounded, color: Color(0xFF8FD8FF), size: 16),
                Text('$freezes', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _InfoTile({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: AppFonts.marquee(26)),
              Text(label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5, height: 1.15)),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Resumen de logros en el inicio: progreso y los últimos conseguidos.
class _AchievementsStrip extends StatelessWidget {
  final VoidCallback onTap;
  const _AchievementsStrip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ach = Achievements.instance;
    return ListenableBuilder(
      listenable: ach,
      builder: (context, _) {
        final unlocked = ach.progress.unlocked;
        final byId = {for (final a in ach.catalog) a.id: a};
        final recent = unlocked.reversed.map((id) => byId[id]).whereType<Achievement>().take(4).toList();
        // Siguiente logro: el pendiente más cercano a conseguirse.
        double r(Achievement a) => ach.progress.ratio(a).clamp(0, 0.999).toDouble();
        final next = ach.catalog.where((a) => !unlocked.contains(a.id) && !a.isSocial).toList()
          ..sort((a, b) => r(b).compareTo(r(a)));
        final total = ach.catalog.isEmpty ? 100 : ach.catalog.length;
        return GlassCard(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('${unlocked.length}', style: AppFonts.marquee(34, color: AppColors.accent)),
                Text(' / $total', style: AppFonts.marquee(22, color: AppColors.textMuted)),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: unlocked.length / total,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceHigh,
                      valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  ),
                ),
              ]),
              if (recent.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(children: [
                  for (final a in recent)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Medal(icon: a.icon, tier: tierOf(a), unlocked: true, size: 48),
                    ),
                ]),
              ],
              if (next.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(children: [
                    Medal(
                        icon: next.first.icon,
                        tier: tierOf(next.first),
                        unlocked: false,
                        size: 44,
                        progress: ach.progress.ratio(next.first)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('ach_next').toUpperCase(),
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.2)),
                        Text(Strings.pick(next.first.title),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      ]),
                    ),
                    Text('${ach.progress.current(next.first).clamp(0, next.first.target)}/${next.first.target}',
                        style: AppFonts.marquee(22, color: AppColors.accent)),
                  ]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Aviso de fecha especial (Navidad, Halloween...): +1 punto extra al jugar.
class _SpecialBanner extends StatelessWidget {
  final Map<String, dynamic> day;
  const _SpecialBanner(this.day);

  @override
  Widget build(BuildContext context) {
    final isToday = day['_today'] == true;
    final name = Strings.lang == 'es' ? day['name_es'] : day['name_en'];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: isToday ? AppColors.curtainGradient : null,
        color: isToday ? null : AppColors.surface,
        border: Border.all(color: AppColors.gold.withValues(alpha: isToday ? 0.6 : 0.25)),
      ),
      child: Row(children: [
        Text(_emoji('${day['date_key']}'), style: const TextStyle(fontSize: 30)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$name', style: AppFonts.marquee(24)),
            Text(isToday ? tr('special_today', {'p': day['bonus_points']}) : tr('special_soon', {'d': day['_in']}),
                style: TextStyle(color: isToday ? Colors.white : AppColors.textMuted, fontSize: 12.5)),
          ]),
        ),
      ]),
    );
  }

  static String _emoji(String key) => switch (key) {
        '01-01' => '🎆',
        '02-14' => '💘',
        '10-31' => '🎃',
        '12-01' => '🎂',
        '12-25' => '🎄',
        '12-28' => '🎞️',
        _ => '⭐',
      };
}


/// La claqueta saluda según cómo vaya el día y muestra el nivel del jugador.
class _MascotCard extends StatelessWidget {
  final TodayInfo today;
  final int streak;
  const _MascotCard({required this.today, required this.streak});

  (MascotPose, String) _mood() {
    final g = today.game;
    if (!today.available) return (MascotPose.sleep, tr('mascot_no_challenge'));
    if (today.status == 'finished' && g != null) {
      final r = g.maxPoints > 0 ? g.totalPoints / g.maxPoints : 0.0;
      if (r >= 0.8) return (MascotPose.trophy, tr('mascot_great'));
      if (r >= 0.5) return (MascotPose.thumbsUp, tr('mascot_good'));
      return (MascotPose.wink, tr('mascot_tomorrow'));
    }
    if (today.status == 'in_progress') return (MascotPose.run, tr('mascot_continue'));
    if (streak >= 7) return (MascotPose.fire, tr('mascot_streak', {'n': streak}));
    return (MascotPose.wave, tr('mascot_hello'));
  }

  @override
  Widget build(BuildContext context) {
    final (pose, text) = _mood();
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      child: Column(
        children: [
          MascotSays(pose: pose, text: text),
          const SizedBox(height: 10),
          ListenableBuilder(
            listenable: Achievements.instance,
            builder: (context, _) {
              final lv = PlayerLevel.of(Achievements.instance.progress);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.movie_filter_rounded, size: 16, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(lv.name.toUpperCase(), style: AppFonts.marquee(18, color: AppColors.gold)),
                    const Spacer(),
                    Text(lv.isMax ? tr('level_max') : tr('level_next', {'n': lv.remaining}),
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: lv.progress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}


/// Avatar elegido de la colección, junto a la racha.
class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CineCharacter?>(
      future: Collection.instance.avatar(),
      builder: (context, snap) {
        final c = snap.data;
        if (c == null) return const SizedBox.shrink();
        return Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceHigh,
            border: Border.all(color: genreColor(c.genre), width: 2.5),
          ),
          child: ClipOval(child: Image.asset(c.asset, fit: BoxFit.cover, alignment: Alignment.topCenter)),
        );
      },
    );
  }
}
