import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Symbole VITE : le soleil (8 rayons aux couleurs de la charte, 8 rayons fins, disque jaune, colis).
/// Dessiné en vectoriel, même géométrie que brand/sun.svg (repère de 800 unités centré).
class LetoMark extends StatelessWidget {
  final double size;

  /// Couleur des rayons fins : noir sur fond clair, blanc sur fond sombre
  final Color ink;
  const LetoMark({
    super.key,
    this.size = 48,
    this.ink = const Color(0xFF1A1A1A),
    this.t = 0,
  });

  /// Version pour fond sombre (rayons fins blancs)
  const LetoMark.onAccent({super.key, this.size = 48, this.t = 0})
    : ink = Colors.white;

  /// Avancement de l'animation de démarrage (0 = logo fixe, identique au splash natif)
  final double t;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'VITE',
    child: CustomPaint(size: Size.square(size), painter: _SunPainter(ink, t)),
  );
}

/// Courbe en cloche : 0 hors de la fenêtre [start, start + width], 1 au milieu
double _bump(double t, double start, double width) {
  final x = ((t - start) / width).clamp(0.0, 1.0);
  return math.sin(x * math.pi);
}

class _SunPainter extends CustomPainter {
  final Color ink;

  /// Animation : vague de rayons qui s'allongent tour à tour, léger quart de tour, battement du cœur
  final double t;
  _SunPainter(this.ink, [this.t = 0]);

  static const _rays = [
    Color(0xFFFBC02D),
    Color(0xFFF9A825),
    Color(0xFFF28C1A),
    Color(0xFFE86A17),
    Color(0xFFE86A17),
    Color(0xFFF28C1A),
    Color(0xFFF9A825),
    Color(0xFFFBC02D),
  ];

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 800;
    canvas.translate(s.width / 2, s.height / 2);
    canvas.scale(k);
    // Un huitième de tour, adouci (le logo revient à une position symétrique)
    // Les rayons tournent ; le cœur et le colis restent droits
    canvas.save();
    if (t > 0) canvas.rotate(Curves.easeInOutCubic.transform(t) * math.pi / 4);
    // Rayons colorés (effilés vers le centre, bout arrondi)
    final ray = Path()
      ..moveTo(-24, -192)
      ..quadraticBezierTo(0, -186, 24, -192)
      ..lineTo(35, -311)
      ..arcToPoint(
        const Offset(-35, -311),
        radius: const Radius.circular(35),
        clockwise: false,
      )
      ..close();
    for (var i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 4);
      // Vague : chaque rayon s'allonge à son tour puis revient
      if (t > 0) canvas.scale(1, 1 + 0.16 * _bump(t, i * 0.07, 0.34));
      canvas.drawPath(ray, Paint()..color = _rays[i]);
      canvas.restore();
    }
    // Rayons fins, alternativement longs et courts
    final thin = Paint()..color = ink;
    for (var i = 0; i < 8; i++) {
      final r2 = i.isEven ? 384.0 : 344.0;
      canvas.save();
      canvas.rotate(math.pi / 8 + i * math.pi / 4);
      if (t > 0) canvas.scale(1, 1 + 0.1 * _bump(t, 0.035 + i * 0.07, 0.34));
      canvas.drawRRect(
        RRect.fromLTRBR(-11, -r2, 11, -202, const Radius.circular(11)),
        thin,
      );
      canvas.restore();
    }
    canvas.restore();
    canvas.drawCircle(
      Offset.zero,
      155 * (1 + 0.05 * _bump(t, 0.45, 0.4)),
      Paint()..color = const Color(0xFFFBC02D),
    );
    // Colis isométrique
    final k1 = Paint()..color = const Color(0xFF1A1A1A);
    final yellow = Paint()..color = const Color(0xFFFBC02D);
    canvas.drawPath(
      Path()
        ..moveTo(0, -89)
        ..lineTo(80, -43)
        ..lineTo(80, 47)
        ..lineTo(0, 93)
        ..lineTo(-80, 47)
        ..lineTo(-80, -43)
        ..close(),
      k1,
    );
    canvas.drawPath(
      Path()
        ..moveTo(4, 3)
        ..lineTo(72, -36)
        ..lineTo(72, 43)
        ..lineTo(4, 82)
        ..close(),
      Paint()..color = const Color(0xFFF28C1A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-72, -40)
        ..lineTo(-68, -42)
        ..lineTo(2, -2)
        ..lineTo(2, 82)
        ..lineTo(-2, 82)
        ..lineTo(-2, 2)
        ..close(),
      yellow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(2, -2)
        ..lineTo(70, -41)
        ..lineTo(72, -37)
        ..lineTo(4, 2)
        ..close(),
      yellow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-44, -60)
        ..lineTo(26, -20)
        ..lineTo(46, -32)
        ..lineTo(-24, -72)
        ..close(),
      yellow,
    );
  }

  @override
  bool shouldRepaint(_SunPainter old) => old.ink != ink || old.t != t;
}
