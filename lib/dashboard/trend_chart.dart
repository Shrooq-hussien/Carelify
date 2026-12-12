import 'package:flutter/material.dart';

/// Small dependency-free line chart (no extra package to install).
///
/// [values] are drawn oldest -> newest, left to right. [guides] draw faint
/// horizontal lines (used for the PHQ-9 / GAD-7 band cut-offs, Handbook
/// Ch. 8.2). Set [showLabels] false when the numbers would be meaningless.
class TrendChart extends StatelessWidget {
  final List<double> values;
  final double maxY;
  final List<double> guides;
  final Color color;
  final bool showLabels;
  final double height;

  const TrendChart({
    super.key,
    required this.values,
    required this.maxY,
    this.guides = const [],
    this.color = const Color(0xFF139A9A),
    this.showLabels = true,
    this.height = 140,
  });

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendPainter(
          values: values,
          maxY: maxY,
          guides: guides,
          color: color,
          showLabels: showLabels,
          gridColor: dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          labelColor: dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<double> values;
  final double maxY;
  final List<double> guides;
  final Color color;
  final bool showLabels;
  final Color gridColor;
  final Color labelColor;

  _TrendPainter({
    required this.values,
    required this.maxY,
    required this.guides,
    required this.color,
    required this.showLabels,
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double left = showLabels ? 28 : 8;
    const double right = 10;
    const double top = 10;
    const double bottom = 10;
    final double w = size.width - left - right;
    final double h = size.height - top - bottom;
    if (w <= 0 || h <= 0 || maxY <= 0) return;

    double yFor(double v) {
      final double cv = v < 0 ? 0 : (v > maxY ? maxY : v);
      return top + h * (1 - cv / maxY);
    }
    double xFor(int i) =>
        values.length == 1 ? left + w / 2 : left + w * i / (values.length - 1);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    // baseline
    canvas.drawLine(Offset(left, yFor(0)), Offset(left + w, yFor(0)), gridPaint);
    for (final g in guides) {
      final y = yFor(g);
      canvas.drawLine(Offset(left, y), Offset(left + w, y), gridPaint);
      if (showLabels) {
        final tp = TextPainter(
          text: TextSpan(
            text: g.toInt().toString(),
            style: TextStyle(fontSize: 10, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(0, y - tp.height / 2));
      }
    }

    if (values.isEmpty) return;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final p = Offset(xFor(i), yFor(values[i]));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    if (values.length > 1) canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = color;
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(Offset(xFor(i), yFor(values[i])), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.values != values ||
      old.maxY != maxY ||
      old.color != color ||
      old.gridColor != gridColor;
}
