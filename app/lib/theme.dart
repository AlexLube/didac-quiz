import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Estética «sala de cine»: negro terciopelo, dorados de marquesina,
/// rojo butaca y luces que se mueven despacio por el fondo.
class AppColors {
  static const background = Color(0xFF060509);
  static const backgroundTop = Color(0xFF14101C);
  static const surface = Color(0xFF15121D);
  static const surfaceHigh = Color(0xFF221D2E);
  static const border = Color(0xFF332C42);
  static const accent = Color(0xFFF2C14E); // dorado de marquesina
  static const amber = accent;
  static const goldDeep = Color(0xFFC8902E);
  static const curtain = Color(0xFFD7263D); // rojo terciopelo
  static const curtainDeep = Color(0xFF7A0E1E);
  static const gold = Color(0xFFFFD978);
  static const success = Color(0xFF2DD4A0);
  static const error = Color(0xFFFF4D5E);
  static const text = Color(0xFFFBF6EC);
  static const textMuted = Color(0xFFA59EB4);

  static const easy = Color(0xFF5BC0FF);
  static const medium = Color(0xFFF2C14E);
  static const hard = Color(0xFFFF5C7A);

  static Color forDifficulty(int d) => d == 1 ? easy : (d == 2 ? medium : hard);

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE9A8), Color(0xFFF2C14E), Color(0xFFC8902E)],
  );

  static const curtainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFB0182E), Color(0xFF5E0A17)],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A1B2E), Color(0xFF120E19)],
  );

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundTop, background],
  );
}

/// Tipografías: Bebas Neue para los rótulos de cartelera y Outfit para el resto.
class AppFonts {
  static const display = 'Bebas';
  static const body = 'Outfit';

  static TextStyle marquee(double size, {Color color = AppColors.text, double spacing = 1.5}) =>
      TextStyle(fontFamily: display, fontSize: size, letterSpacing: spacing, height: 1, color: color);
}

/// Fondo de sala de cine: degradado, dos focos que barren despacio y viñeta.
/// En pantallas anchas (web) centra el contenido con proporción de móvil.
class CinemaBackground extends StatefulWidget {
  final Widget child;
  const CinemaBackground({super.key, required this.child});

  @override
  State<CinemaBackground> createState() => _CinemaBackgroundState();
}

class _CinemaBackgroundState extends State<CinemaBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(painter: _SpotlightPainter(_c.value)),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _DecorPainter()))),
          ),
          const Positioned.fill(
            child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _GrainPainter()))),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final double t;
  _SpotlightPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final a = t * 2 * math.pi;
    void beam(double x, double angle, Color color) {
      final origin = Offset(x, -h * 0.05);
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(origin.dx + math.sin(angle - 0.18) * h * 1.2, h * 1.1)
        ..lineTo(origin.dx + math.sin(angle + 0.18) * h * 1.2, h * 1.1)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [color.withValues(alpha: 0.10), color.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(0, 0, w, h))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
    }

    beam(w * 0.15, 0.35 + 0.18 * math.sin(a), AppColors.gold);
    beam(w * 0.85, -0.35 + 0.18 * math.sin(a + 2.1), const Color(0xFFFFC2D0));
    // Resplandor rojo del telón, abajo
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.6, w, h * 0.4),
      Paint()
        ..shader = RadialGradient(
          center: Alignment.bottomCenter,
          radius: 1.0,
          colors: [AppColors.curtain.withValues(alpha: 0.10), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, h * 0.6, w, h * 0.4)),
    );
    // Viñeta
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          radius: 1.0,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
          stops: const [0.6, 1.0],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) => old.t != t;
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.body,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
      surface: AppColors.surface,
    ),
  );
  return base.copyWith(
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CurtainTransitionsBuilder(),
      TargetPlatform.iOS: CurtainTransitionsBuilder(),
      TargetPlatform.linux: CurtainTransitionsBuilder(),
      TargetPlatform.macOS: CurtainTransitionsBuilder(),
      TargetPlatform.windows: CurtainTransitionsBuilder(),
    }),
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: AppColors.surface,
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 28,
        letterSpacing: 1.4,
        color: AppColors.text,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: const Color(0xFF1A1206),
        disabledBackgroundColor: AppColors.surfaceHigh,
        disabledForegroundColor: AppColors.textMuted,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.border, width: 1.2),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.accent),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.accent.withValues(alpha: 0.18),
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? AppColors.accent : AppColors.textMuted,
          size: 22,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          fontSize: 11,
          color: states.contains(WidgetState.selected) ? AppColors.accent : AppColors.textMuted,
        ),
      ),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: AppColors.accent,
      inactiveTrackColor: AppColors.surfaceHigh,
      thumbColor: AppColors.accent,
      trackHeight: 6,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.accent,
        selectedForegroundColor: const Color(0xFF1A1206),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.accent),
  );
}

/// Transición «cortinilla»: la pantalla nueva se abre desde el centro como un telón.
class CurtainTransitionsBuilder extends PageTransitionsBuilder {
  const CurtainTransitionsBuilder();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final t = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (context, child) => ClipRect(
        clipper: _CurtainClipper(t.value),
        child: Opacity(opacity: (0.4 + t.value * 0.6).clamp(0.0, 1.0), child: child),
      ),
    );
  }
}

class _CurtainClipper extends CustomClipper<Rect> {
  final double v;
  _CurtainClipper(this.v);

  @override
  Rect getClip(Size size) {
    final half = size.width / 2 * v;
    return Rect.fromLTRB(size.width / 2 - half, 0, size.width / 2 + half, size.height);
  }

  @override
  bool shouldReclip(covariant _CurtainClipper old) => old.v != v;
}

/// Grano de película: puntitos fijos casi invisibles que dan textura de cartel antiguo.
/// Decorado fijo de sala: telón rojo en las esquinas superiores, cintas de película
/// con perforaciones a los lados y un halo dorado tras la cabecera. Todo muy tenue.
class _DecorPainter extends CustomPainter {
  const _DecorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final col = math.min(w, 520.0);
    final left = (w - col) / 2, right = left + col;

    // Halo dorado tras la cabecera
    canvas.drawRect(
      Rect.fromLTWH(left, 0, col, h * 0.35),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -1.1),
          radius: 0.9,
          colors: [AppColors.accent.withValues(alpha: 0.13), Colors.transparent],
        ).createShader(Rect.fromLTWH(left, 0, col, h * 0.35)),
    );

    // Telón: dos pliegues en cada esquina superior
    void drape(bool isLeft) {
      final dir = isLeft ? 1.0 : -1.0;
      final x0 = isLeft ? left : right;
      for (var i = 0; i < 3; i++) {
        final width = 46.0 - i * 12;
        final len = 150.0 + i * 38;
        final path = Path()
          ..moveTo(x0 + dir * i * 15, 0)
          ..lineTo(x0 + dir * (i * 15 + width), 0)
          ..quadraticBezierTo(x0 + dir * (i * 15 + width * 0.2), len * 0.55, x0 + dir * (i * 15 + width * 0.55), len)
          ..quadraticBezierTo(x0 + dir * (i * 15 - width * 0.1), len * 0.6, x0 + dir * i * 15, 0)
          ..close();
        canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.curtain.withValues(alpha: 0.34 - i * 0.07), Colors.transparent],
            ).createShader(Rect.fromLTWH(x0 - 60, 0, 120, len)),
        );
      }
    }

    drape(true);
    drape(false);

    // Cintas de película a los lados, con perforaciones
    void strip(double x) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 12, h),
        Paint()..color = Colors.black.withValues(alpha: 0.22),
      );
      final hole = Paint()..color = AppColors.accent.withValues(alpha: 0.10);
      for (var y = 14.0; y < h; y += 26) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x + 3, y, 6, 10), const Radius.circular(2)),
          hole,
        );
      }
    }

    strip(left);
    strip(right - 12);
  }

  @override
  bool shouldRepaint(covariant _DecorPainter old) => false;
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final light = Paint()..color = Colors.white.withValues(alpha: 0.035);
    final dark = Paint()..color = Colors.black.withValues(alpha: 0.12);
    final n = (size.width * size.height / 900).clamp(200, 1400).toInt();
    for (var i = 0; i < n; i++) {
      canvas.drawCircle(Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
          rnd.nextDouble() * 0.9 + 0.3, i.isEven ? light : dark);
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter old) => false;
}
