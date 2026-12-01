import 'dart:async';

import 'package:flutter/material.dart';

/// Pantalla de marca de Macacaweke Studio: aparece SIEMPRE al abrir la app
/// (regla del estudio para todo lo que crea). Un toque la salta.
class BrandIntro extends StatefulWidget {
  final Widget next;
  final Duration duration;
  const BrandIntro({super.key, required this.next, this.duration = const Duration(milliseconds: 2200)});

  @override
  State<BrandIntro> createState() => _BrandIntroState();
}

class _BrandIntroState extends State<BrandIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..forward();
  bool _done = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(widget.duration + const Duration(milliseconds: 300), _finish);
  }

  void _finish() {
    if (mounted && !_done) setState(() => _done = true);
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _done
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.next)
          : GestureDetector(
              key: const ValueKey('intro'),
              behavior: HitTestBehavior.opaque,
              onTap: _finish,
              child: Scaffold(
                backgroundColor: const Color(0xFF14100D),
                body: Center(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      final t = Curves.easeOutCubic.transform((_c.value / 0.45).clamp(0.0, 1.0));
                      final out = 1 - ((_c.value - 0.85) / 0.15).clamp(0.0, 1.0);
                      return Opacity(
                        opacity: t * out,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - t)),
                          child: Semantics(
                            label: 'Macacaweke Studio',
                            child: ExcludeSemantics(
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Image.asset('assets/brand/macacaweke.png', width: 260),
                                const SizedBox(height: 6),
                                const Text('STUDIO',
                                    style: TextStyle(
                                        color: Color(0xFFF3E6C8),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 7)),
                              ]),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
