import 'package:flutter/material.dart';

import '../theme.dart';

/// Las 25 poses de la claqueta, en el orden de la lámina original.
enum MascotPose {
  wave, // 1
  cheer, // 2
  think, // 3
  surprised, // 4
  sleep, // 5
  sad, // 6
  laugh, // 7
  point, // 8
  trophy, // 9
  popcorn, // 10
  thumbsUp, // 11
  wink, // 12
  angry, // 13
  shy, // 14
  cool, // 15
  reading, // 16
  detective, // 17
  run, // 18
  hello, // 19
  facepalm, // 20
  love, // 21
  megaphone, // 22
  glasses3d, // 23
  fire, // 24
  medal, // 25
  torch, // 26 linterna de proyector
  joy, // 27 salto de alegría con confeti
  ticket, // 28 con una entrada
  doorman, // 29 portero de sala
  peek, // 30 asomándose
}

/// La claqueta mascota, con un balanceo suave para que tenga vida.
class Mascot extends StatefulWidget {
  final MascotPose pose;
  final double size;
  final bool animate;
  const Mascot({super.key, required this.pose, this.size = 120, this.animate = true});

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = (widget.pose.index + 1).toString().padLeft(2, '0');
    final image = Image.asset(
      'assets/mascot/pose_$n.png',
      height: widget.size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => SizedBox(height: widget.size),
    );
    if (!widget.animate) return image;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Transform.translate(
          offset: Offset(0, -6 * t),
          child: Transform.rotate(angle: (t - 0.5) * 0.05, child: child),
        );
      },
      child: image,
    );
  }
}

/// Mascota con un bocadillo de texto al lado.
class MascotSays extends StatelessWidget {
  final MascotPose pose;
  final String text;
  final double size;
  const MascotSays({super.key, required this.pose, required this.text, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Mascot(pose: pose, size: size),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
            ),
            child: Text(text,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3)),
          ),
        ),
      ],
    );
  }
}
