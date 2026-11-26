import 'dart:math';
import 'package:flutter/material.dart';

/// Mini grafica de la magnitud de aceleracion en tiempo real.
class Sparkline extends StatelessWidget {
  final List<double> values;
  const Sparkline({super.key, required this.values});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 60,
    width: double.infinity,
    child: CustomPaint(
      painter: _P(List.of(values), Theme.of(context).colorScheme.primary),
    ),
  );
}

class _P extends CustomPainter {
  final List<double> v;
  final Color color;
  _P(this.v, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (v.length < 2) return;
    final lo = v.reduce(min);
    final hi = max(v.reduce(max), lo + 1);
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final x = size.width * i / (v.length - 1);
      final y = size.height * (1 - (v[i] - lo) / (hi - lo));
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _P old) => true;
}
