import 'package:flutter/material.dart';

import '../strings.dart';
import '../theme.dart';
import 'marquee.dart';

/// Logotipo de DidacCine Quiz: claqueta dorada + rótulo de marquesina + cinta roja «QUIZ».
class DidacLogo extends StatelessWidget {
  final double size;
  const DidacLogo({super.key, this.size = 1});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('app_name'),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(width: 54 * size, height: 54 * size, child: const CustomPaint(painter: _ClapperPainter())),
            SizedBox(width: 10 * size),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GoldText('DIDACCINE', style: AppFonts.marquee(36 * size, spacing: 2.5)),
                SizedBox(height: 3 * size),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 9 * size, vertical: 2 * size),
                    decoration: BoxDecoration(
                      gradient: AppColors.curtainGradient,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(color: AppColors.curtain.withValues(alpha: 0.45), blurRadius: 8)],
                    ),
                    child: Text('QUIZ',
                        style: AppFonts.marquee(17 * size, color: Colors.white, spacing: 3)),
                  ),
                  SizedBox(width: 8 * size),
                  Text('·  1950',
                      style: TextStyle(fontSize: 9.5 * size, letterSpacing: 2, color: AppColors.textMuted)),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClapperPainter extends CustomPainter {
  const _ClapperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 54;
    canvas.scale(s);
    const ink = Color(0xFF1B1522);
    final gold = Paint()..shader = AppColors.goldGradient.createShader(const Rect.fromLTWH(0, 0, 54, 54));
    final stroke = Paint()
      ..shader = AppColors.goldGradient.createShader(const Rect.fromLTWH(0, 0, 54, 54))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    // Resplandor
    canvas.drawCircle(const Offset(27, 29), 25,
        Paint()..shader = RadialGradient(colors: [AppColors.accent.withValues(alpha: 0.22), Colors.transparent])
            .createShader(Rect.fromCircle(center: const Offset(27, 29), radius: 25)));

    // Cuerpo de la claqueta
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(5, 22, 44, 27), const Radius.circular(4));
    canvas.drawRRect(body, Paint()..color = ink);
    canvas.drawRRect(body, stroke);
    final line = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.8)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(11, 31), const Offset(43, 31), line);
    canvas.drawLine(const Offset(11, 37), const Offset(36, 37), line);
    canvas.drawLine(const Offset(11, 43), const Offset(30, 43), line);

    // Tapa articulada (abierta)
    canvas.save();
    canvas.translate(6, 20);
    canvas.rotate(-0.26);
    final lid = RRect.fromRectAndRadius(const Rect.fromLTWH(0, -11, 44, 11), const Radius.circular(3));
    canvas.save();
    canvas.clipRRect(lid);
    canvas.drawRect(const Rect.fromLTWH(0, -11, 44, 11), Paint()..color = ink);
    for (var i = -1; i < 6; i++) {
      final x = i * 10.0;
      canvas.drawPath(
        Path()
          ..moveTo(x + 3, -11)
          ..lineTo(x + 9, -11)
          ..lineTo(x + 5, 0)
          ..lineTo(x - 1, 0)
          ..close(),
        gold,
      );
    }
    canvas.restore();
    canvas.drawRRect(lid, stroke);
    canvas.restore();

    // Bisagra
    canvas.drawCircle(const Offset(6, 20), 2.4, Paint()..color = AppColors.curtain);
    canvas.drawCircle(const Offset(6, 20), 2.4, stroke..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant _ClapperPainter old) => false;
}
