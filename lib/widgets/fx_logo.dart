// lib/widgets/fx_logo.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../config/constants.dart';

class FxLogo extends StatelessWidget {
  final double size;
  final bool showBorder;
  final Color? color;

  const FxLogo({
    super.key,
    this.size = 72,
    this.showBorder = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.or;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _StarPainter(color: c)),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  const _StarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width * 0.46;
    final dotR = size.width * 0.09;
    final centerR = size.width * 0.07;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 8 branches à 45° d'intervalle
    for (int i = 0; i < 8; i++) {
      final angle = (i * pi / 4) - pi / 2;
      final ex = cx + outerR * cos(angle);
      final ey = cy + outerR * sin(angle);

      // Ligne du centre vers l'extrémité
      canvas.drawLine(Offset(cx, cy), Offset(ex, ey), linePaint);

      // Cercle à l'extrémité
      canvas.drawCircle(Offset(ex, ey), dotR, dotPaint);
    }

    // Cercle central
    canvas.drawCircle(Offset(cx, cy), centerR, dotPaint);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}

// Avatar compact pour les messages
class FxAvatar extends StatelessWidget {
  final double size;
  const FxAvatar({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.noir,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: FxLogo(size: size * 0.65, color: AppColors.or),
      ),
    );
  }
}