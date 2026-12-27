import 'package:flutter/material.dart';

import '../data/characters.dart';
import '../services/collection.dart';
import '../strings.dart';
import '../widgets/logo.dart';
import '../widgets/marquee.dart';
import '../widgets/mascot.dart';
import '../widgets/poster.dart';
import 'collection_screen.dart';
import 'duels_screen.dart';
import 'moviola_daily_screen.dart';
import 'moviola_room_screen.dart';
import 'moviola_screen.dart';
import 'mystery_screen.dart';
import 'solutions_screen.dart';

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

/// Pestaña «Jugar»: todos los modos a la vista, agrupados.
class GamesTab extends StatelessWidget {
  const GamesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 110),
      children: [
        const Align(alignment: Alignment.centerLeft, child: DidacLogo()),
        const SizedBox(height: 16),
        SectionTitle(tr('moviola_title')),
        const MoviolaPoster(),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ModePoster(
              art: 'diaria',
              compact: true,
              title: tr('moviola_daily'),
              subtitle: tr('tile_daily_sub'),
              pose: MascotPose.trophy,
              colors: const [Color(0xFF8A6A22), Color(0xFF33260D)],
              onTap: () => _open(context, const MoviolaDailyScreen()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ModePoster(
              art: 'tele',
              compact: true,
              title: tr('moviola_tv'),
              subtitle: tr('tile_tv_sub'),
              pose: MascotPose.wave,
              colors: const [Color(0xFF2A4C8F), Color(0xFF101C38)],
              onTap: () => _open(context, const MoviolaRoomScreen()),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        SectionTitle(tr('billboard')),
        ModePoster(
          art: 'misteriosa',
          title: tr('tile_mystery'),
          subtitle: tr('tile_mystery_sub'),
          pose: MascotPose.torch,
          colors: const [Color(0xFF6A3590), Color(0xFF2B1238)],
          onTap: () => _open(context, const MysteryScreen()),
        ),
        const SizedBox(height: 12),
        ModePoster(
          art: 'duelos',
          title: tr('tile_duels'),
          subtitle: tr('tile_duels_sub'),
          pose: MascotPose.doorman,
          colors: const [Color(0xFFA8432A), Color(0xFF3B170D)],
          onTap: () => _open(context, const DuelsScreen()),
        ),
        const SizedBox(height: 12),
        ModePoster(
          art: 'coleccion',
          title: tr('tile_collection'),
          subtitle: tr('tile_collection_sub', {'n': Collection.unlocked().length, 't': cineCharacters.length}),
          pose: MascotPose.ticket,
          colors: const [Color(0xFF1F6B5C), Color(0xFF0C2B26)],
          onTap: () => _open(context, const CollectionScreen()),
        ),
        const SizedBox(height: 12),
        ModePoster(
          art: 'soluciones',
          title: tr('tile_solutions'),
          subtitle: tr('tile_solutions_sub'),
          pose: MascotPose.reading,
          colors: const [Color(0xFF8A6A22), Color(0xFF33260D)],
          onTap: () => _open(context, const SolutionsScreen()),
        ),
      ],
    );
  }
}

/// Cartel de «La moviola», usado en Hoy y en Jugar.
class MoviolaPoster extends StatelessWidget {
  const MoviolaPoster({super.key});

  @override
  Widget build(BuildContext context) {
    return ModePoster(
      art: 'moviola',
      title: tr('tile_moviola'),
      subtitle: tr('tile_moviola_sub'),
      pose: MascotPose.point,
      colors: const [Color(0xFF1F6F6A), Color(0xFF0B2624)],
      onTap: () => _open(context, const MoviolaScreen()),
    );
  }
}
