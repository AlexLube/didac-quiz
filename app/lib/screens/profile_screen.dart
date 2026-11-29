import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../config.dart';
import '../models.dart';
import '../services/ads.dart';
import '../services/achievements.dart';
import '../services/api.dart';
import '../services/reminders.dart';
import '../services/sfx.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/cinema.dart';
import '../widgets/common.dart';
import '../widgets/follow_card.dart';
import 'admin_screen.dart';
import 'auth_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final p = state.profile;
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _Header(p),
                  const SizedBox(height: 20),
                  if (p == null) ...[
                    FilledButton(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const AccountScreen())),
                      child: Text(tr('create_account')),
                    ),
                    const SizedBox(height: 18),
                    const FollowCard(),
                    const SizedBox(height: 18),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(child: _Stat(tr('streak'), '${p.streakCurrent}')),
                        const SizedBox(width: 12),
                        Expanded(child: _Stat(tr('best_streak'), '${p.streakBest}')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(tr('badges'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    BadgeRow(bestStreak: p.streakBest),
                    const SizedBox(height: 18),
                    const FollowCard(),
                    const SizedBox(height: 18),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.place_rounded, color: AppColors.amber),
                        title: Text('${p.cityName}, ${Strings.pick(p.countryName)}'),
                        subtitle: Text(p.canChangeLocation
                            ? tr('change_location')
                            : tr('location_available_on', {
                                'd': '${p.locationChangeAvailableOn.day}/${p.locationChangeAvailableOn.month}/${p.locationChangeAvailableOn.year}'
                              })),
                        onTap: p.canChangeLocation ? () => _changeLocation(context) : null,
                      ),
                    ),
                    if (p.authMethod == 'password')
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.key_rounded, color: AppColors.amber),
                          title: Text(tr('new_recovery_code')),
                          onTap: () => _newRecoveryCode(context),
                        ),
                      ),
                  ],
                  const _ReminderTile(),
                  const _SoundTile(),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.translate_rounded, color: AppColors.amber),
                      title: Text(tr('language')),
                      trailing: SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 'es', label: Text('ES')),
                          ButtonSegment(value: 'en', label: Text('EN')),
                        ],
                        selected: {Strings.lang},
                        onSelectionChanged: (s) => state.setLanguage(s.first),
                      ),
                    ),
                  ),
                  if (Supabase.instance.client.auth.currentUser != null)
                    FutureBuilder<bool>(
                      future: state.api.isAdmin().catchError((_) => false),
                      builder: (context, snap) => snap.data == true
                          ? Card(
                              child: ListTile(
                                leading: const Icon(Icons.dashboard_customize_rounded, color: AppColors.gold),
                                title: const Text('Administración'),
                                subtitle: const Text('Panel, preguntas y retos'),
                                onTap: () => Navigator.of(context)
                                    .push(MaterialPageRoute(builder: (_) => AdminScreen(api: state.api))),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.privacy_tip_rounded, color: AppColors.amber),
                      title: Text(tr('privacy')),
                      onTap: () => launchUrl(Uri.parse(Config.privacyUrl),
                          mode: LaunchMode.externalApplication),
                    ),
                  ),
                  if (p != null) ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.logout_rounded),
                        title: Text(tr('logout')),
                        onTap: () => state.logout(),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.delete_forever_rounded, color: AppColors.error),
                        title: Text(tr('delete_account'),
                            style: const TextStyle(color: AppColors.error)),
                        onTap: () => _deleteAccount(context),
                      ),
                    ),
                  ] else
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.login_rounded),
                        title: Text(tr('login')),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AccountScreen(startWithLogin: true))),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(tr('legal_notice'),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            const BannerSlot(),
          ],
        );
      },
    );
  }

  Future<void> _changeLocation(BuildContext context) async {
    String? country;
    City? city;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('change_location'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              LocationPicker(onChanged: (c, ci) {
                country = c;
                city = ci;
              }),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('save'))),
            ],
          ),
        ),
      ),
    );
    if (ok != true || country == null || city == null) return;
    try {
      final p = await AppState.instance.api.updateLocation(country!, city!.id);
      AppState.instance.setProfile(p);
    } on ApiError catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  Future<void> _newRecoveryCode(BuildContext context) async {
    try {
      final code = await AppState.instance.api.regenerateRecoveryCode();
      if (!context.mounted) return;
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => RecoveryCodeScreen(code: code)));
    } on ApiError catch (e) {
      if (context.mounted) showSnack(context, e.message);
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('delete_account')),
        content: Text(tr('delete_account_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('delete'), style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await AppState.instance.deleteAccount();
    } catch (_) {
      if (context.mounted) showSnack(context, tr('error_generic'));
    }
  }
}

class _Header extends StatelessWidget {
  final Profile? p;
  const _Header(this.p);

  @override
  Widget build(BuildContext context) {
    final name = p?.alias ?? tr('guest');
    return ListenableBuilder(
      listenable: Achievements.instance,
      builder: (context, _) {
        // Marco dorado de fan: tiene las dos medallas «Síguenos».
        final fan = p != null && Achievements.instance.isFan;
        final avatar = CircleAvatar(
          radius: 34,
          backgroundColor: AppColors.amber,
          foregroundColor: Colors.black,
          child: Text(name.characters.first.toUpperCase(),
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
        );
        return Row(
          children: [
            fan
                ? Container(
                    padding: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(colors: [
                        Color(0xFFFFE9A8), Color(0xFFC8902E), Color(0xFFFFF4D1), Color(0xFFC8902E), Color(0xFFFFE9A8)
                      ]),
                      boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.45), blurRadius: 16)],
                    ),
                    child: avatar,
                  )
                : avatar,
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                if (fan)
                  Text(tr('fan_badge').toUpperCase(),
                      style: const TextStyle(
                          color: AppColors.gold, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
              ]),
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border, width: 1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}


/// Interruptor del aviso diario con selector de hora.
class _ReminderTile extends StatefulWidget {
  const _ReminderTile();

  @override
  State<_ReminderTile> createState() => _ReminderTileState();
}

class _ReminderTileState extends State<_ReminderTile> {
  bool _on = false;
  TimeOfDay _at = const TimeOfDay(hour: 20, minute: 30);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final on = await Reminders.instance.isEnabled();
    final t = await Reminders.instance.time();
    if (mounted) setState(() {
      _on = on;
      _at = t;
    });
  }

  Future<void> _toggle(bool value) async {
    if (!value) {
      await Reminders.instance.disable();
      if (mounted) setState(() => _on = false);
      return;
    }
    final picked = await showTimePicker(context: context, initialTime: _at);
    if (picked == null || !mounted) return;
    final ok = await Reminders.instance.enable(picked);
    if (!mounted) return;
    if (!ok) showSnack(context, tr('reminder_denied'));
    setState(() {
      _on = ok;
      _at = picked;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!Reminders.instance.supported) return const SizedBox.shrink();
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.notifications_active_rounded, color: AppColors.amber),
        title: Text(tr('reminder_setting')),
        subtitle: Text(_on ? tr('reminder_at', {'t': _at.format(context)}) : tr('reminder_off')),
        value: _on,
        onChanged: _toggle,
      ),
    );
  }
}


/// Interruptor de los efectos de sonido.
class _SoundTile extends StatefulWidget {
  const _SoundTile();

  @override
  State<_SoundTile> createState() => _SoundTileState();
}

class _SoundTileState extends State<_SoundTile> {
  @override
  void initState() {
    super.initState();
    Sfx.instance.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.volume_up_rounded, color: AppColors.amber),
        title: Text(tr('sfx_setting')),
        value: Sfx.instance.enabled,
        onChanged: (v) async {
          await Sfx.instance.setEnabled(v);
          if (v) Sfx.instance.ok();
          if (mounted) setState(() {});
        },
      ),
    );
  }
}
