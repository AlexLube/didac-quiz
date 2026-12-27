import 'package:flutter/material.dart';

import '../data/characters.dart';
import '../services/achievements.dart';
import '../services/collection.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/poster.dart';
import '../widgets/marquee.dart';
import '../widgets/mascot.dart';

/// Colección de personajes: se desbloquean jugando partidas.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  static int gamesPlayed() => Achievements.instance.progress.values['games'] ?? 0;

  @override
  Widget build(BuildContext context) {
    final games = gamesPlayed();
    final got = cineCharacters.where((c) => c.unlockedWith(games)).length;
    final next = cineCharacters.where((c) => !c.unlockedWith(games)).fold<CineCharacter?>(null, (a, c) => a ?? c);
    return Scaffold(
      appBar: AppBar(title: Text(tr('collection_title'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ModeHeader('coleccion'),
            const Center(child: Mascot(pose: MascotPose.ticket, size: 110)),
            const SizedBox(height: 6),
            Text(tr('collection_count', {'n': '$got', 'm': '${cineCharacters.length}'}),
                style: AppFonts.marquee(26, color: AppColors.accent)),
            const SizedBox(height: 4),
            Text(
                next == null
                    ? tr('collection_done')
                    : tr('collection_next', {'n': '${next.gamesNeeded - games}'}),
                style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 16),
            for (final g in cineGenres) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Text(Strings.lang == 'en' ? g.en : g.es, style: AppFonts.marquee(20)),
              ),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.5,
                children: [
                  for (final c in cineCharacters.where((c) => c.genre == g.key)) _Tile(c, c.unlockedWith(games)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final CineCharacter c;
  final bool open;
  const _Tile(this.c, this.open);

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(c.asset, fit: BoxFit.contain, filterQuality: FilterQuality.medium);
    return GlassCard(
      padding: const EdgeInsets.all(8),
      borderColor: open ? genreColor(c.genre).withValues(alpha: 0.7) : null,
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(height: 320, child: open ? img : _silhouette(img)),
              const SizedBox(height: 12),
              Text(open ? (Strings.lang == 'en' ? c.en : c.es) : '???',
                  textAlign: TextAlign.center, style: AppFonts.marquee(24, color: AppColors.accent)),
              if (open) ...[
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () async {
                    await Collection.instance.setAvatar(c);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(tr('avatar_use')),
                ),
              ],
              if (!open)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(tr('collection_locked', {'n': '${c.gamesNeeded}'}),
                      textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
                ),
            ]),
          ),
        ),
      ),
      child: Column(children: [
        Expanded(child: open ? img : _silhouette(img)),
        const SizedBox(height: 6),
        Text(open ? (Strings.lang == 'en' ? c.en : c.es) : '???',
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: open ? AppColors.text : AppColors.textMuted)),
      ]),
    );
  }

  Widget _silhouette(Widget img) => ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0xFF0B0A10), BlendMode.srcATop),
        child: Opacity(opacity: 0.85, child: img),
      );
}
