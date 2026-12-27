import 'package:flutter/material.dart';

import '../theme.dart';
import 'marquee.dart';
import 'mascot.dart';

/// Cartel apaisado de un modo de juego: ilustración con el tercio izquierdo
/// oscuro para el rótulo. Si la ilustración no está, queda el degradado y la
/// claqueta.
class ModePoster extends StatelessWidget {
  final String art;
  final String title, subtitle;
  final MascotPose pose;
  final List<Color> colors;
  final VoidCallback onTap;
  final bool compact;
  const ModePoster(
      {super.key,
      required this.art,
      required this.title,
      required this.subtitle,
      required this.pose,
      required this.colors,
      required this.onTap,
      this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: '$title. $subtitle',
        child: AspectRatio(
          aspectRatio: compact ? 16 / 11 : 16 / 8.2,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 16, offset: const Offset(0, 8)),
              ],
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.32), width: 1.2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ExcludeSemantics(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ArtImage(art, fallback: _Fallback(pose: pose, colors: colors, size: compact ? 82 : 118)),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: compact ? Alignment.bottomCenter : Alignment.centerLeft,
                          end: compact ? Alignment.topCenter : Alignment.centerRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.88),
                            Colors.black.withValues(alpha: 0.45),
                            Colors.transparent,
                          ],
                          stops: const [0, 0.5, 0.82],
                        ),
                      ),
                    ),
                    Positioned(
                      left: compact ? 12 : 16,
                      right: compact ? 10 : 120,
                      bottom: compact ? 10 : 14,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GoldText(title.toUpperCase(),
                              style: AppFonts.marquee(compact ? 21 : 32, spacing: 1)),
                          const SizedBox(height: 3),
                          Text(subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: compact ? 11 : 12.5,
                                  height: 1.2,
                                  color: AppColors.text.withValues(alpha: 0.85))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ilustración de `assets/art/`.
class ArtImage extends StatelessWidget {
  final String name;
  final Widget fallback;
  const ArtImage(this.name, {super.key, this.fallback = const SizedBox.shrink()});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/art/$name.webp',
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// Cabecera ilustrada de la pantalla de un modo, que se funde con el fondo.
class ModeHeader extends StatelessWidget {
  final String art;
  const ModeHeader(this.art, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 16 / 7,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ArtImage(art, fallback: const DecoratedBox(decoration: BoxDecoration(color: AppColors.surface))),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [AppColors.background.withValues(alpha: 0.85), Colors.transparent],
                    ),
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

class _Fallback extends StatelessWidget {
  final MascotPose pose;
  final List<Color> colors;
  final double size;
  const _Fallback({required this.pose, required this.colors, required this.size});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
      ),
      child: Align(alignment: const Alignment(0.95, -0.4), child: Mascot(pose: pose, size: size, animate: false)),
    );
  }
}
