import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Logo BeratIdeal: ikon gauge. [onDark] = kotak putih (untuk latar biru).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter(onDark)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.onDark);
  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final bg = Paint()..color = onDark ? Colors.white : AppColors.primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w * 0.30)),
      bg,
    );

    final center = Offset(w / 2, size.height * 0.58);
    final r = w * 0.30;
    final strokeW = w * 0.09;
    final rect = Rect.fromCircle(center: center, radius: r);

    final light = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFBCD8EF);
    canvas.drawArc(rect, math.pi, math.pi, false, light);

    final green = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2E9E6B);
    canvas.drawArc(rect, math.pi * 1.33, math.pi * 0.34, false, green);

    final fg = Paint()
      ..color = onDark ? AppColors.primary : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 0.7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(center.dx, center.dy - r * 0.85), fg);
    canvas.drawCircle(
      center,
      strokeW * 0.75,
      Paint()..color = onDark ? AppColors.primary : Colors.white,
    );
    canvas.drawLine(
      Offset(center.dx - r * 0.6, center.dy + r * 0.5),
      Offset(center.dx + r * 0.6, center.dy + r * 0.5),
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.onDark != onDark;
}

/// Teks "BeratIdeal" ("Ideal" tebal).
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key, this.fontSize = 22, this.onDark = false});

  final double fontSize;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          color: onDark ? Colors.white : AppColors.textDark,
          letterSpacing: -0.3,
        ),
        children: [
          const TextSpan(
            text: 'Berat',
            style: TextStyle(fontWeight: FontWeight.w400),
          ),
          TextSpan(
            text: 'Ideal',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: onDark ? Colors.white : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
