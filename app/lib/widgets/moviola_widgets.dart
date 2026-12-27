import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../strings.dart';
import '../theme.dart';
import 'marquee.dart';

const moviolaThemes = ['all', '80s', '90s', 'spain', 'animation', 'horror', 'awards', 'family'];

class MoviolaThemePicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const MoviolaThemePicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in moviolaThemes)
          ChoiceChip(label: Text(tr('theme_$t')), selected: t == value, onSelected: (_) => onChanged(t)),
      ]);
}

/// Fotograma 16:9, con desenfoque opcional.
class MoviolaStill extends StatelessWidget {
  final String url;
  final int blur;
  final VoidCallback? onBroken;
  const MoviolaStill({super.key, required this.url, this.blur = 0, this.onBroken});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ImageFiltered(
            enabled: blur > 0,
            imageFilter: ImageFilter.blur(sigmaX: blur * 7.0, sigmaY: blur * 7.0),
            child: Image.network(
              url,
              key: ValueKey(url),
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, __, ___) => Center(
                child: TextButton(onPressed: onBroken, child: Text(tr('moviola_broken'))),
              ),
            ),
          ),
        ),
      );
}

/// Línea de tiempo de más antigua a más reciente, con huecos si [onSlot] no es nulo.
class MoviolaTimeline extends StatelessWidget {
  final List<({String title, int year})> line;
  final ValueChanged<int>? onSlot;
  const MoviolaTimeline({super.key, required this.line, this.onSlot});

  @override
  Widget build(BuildContext context) {
    Widget slot(int i) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton.icon(
            onPressed: () => onSlot!(i),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(i == 0
                ? tr('moviola_before', {'y': '${line.first.year}'})
                : i == line.length
                    ? tr('moviola_after', {'y': '${line.last.year}'})
                    : tr('moviola_between', {'a': '${line[i - 1].year}', 'b': '${line[i].year}'})),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i <= line.length; i++) ...[
        // Entre dos cartas del mismo año no hace falta hueco: valen los de los lados.
        if (onSlot != null && line.isNotEmpty && (i == 0 || i == line.length || line[i - 1].year != line[i].year))
          slot(i),
        if (i < line.length)
          Card(
            child: ListTile(
              leading: Text('${line[i].year}', style: AppFonts.marquee(24, color: AppColors.accent)),
              title: Text(line[i].title),
            ),
          ),
      ],
    ]);
  }
}

class MoviolaReveal extends StatelessWidget {
  final String title;
  final int year;
  /// null: sin veredicto (en la tele).
  final bool? correct;
  const MoviolaReveal({super.key, required this.title, required this.year, this.correct});

  @override
  Widget build(BuildContext context) => GlassCard(
        borderColor: correct == null ? AppColors.accent : (correct! ? AppColors.success : AppColors.error),
        child: Column(children: [
          if (correct != null)
            Text(tr(correct! ? 'moviola_right' : 'moviola_wrong'),
                style: TextStyle(fontWeight: FontWeight.w800, color: correct! ? AppColors.success : AppColors.error)),
          Text('$title ($year)', textAlign: TextAlign.center, style: AppFonts.marquee(26)),
        ]),
      );
}
