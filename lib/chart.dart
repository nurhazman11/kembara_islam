import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';

/// The same coordinates drive the voyage, hit targets and camera.
class ChartLayout {
  ChartLayout(this.size) {
    final w = size.width, h = size.height;
    portrait = w < h * 1.04;
    compact = h < 485;
    final top = compact ? 43.0 : math.min(126.0, h * .148);
    final bottom = portrait
        ? math.min(118.0, h * .147)
        : compact
        ? 10.0
        : 32.0;
    final available = h - top - bottom;
    diameter = math.min(180.0, math.min(w * .23, available * .226));
    origin = Offset(w / 2, top + available / 2 - diameter * .04);
    radiusY = (available - diameter * 1.36) / 2;
    radiusX = math.min(w / 2 - diameter * .63, radiusY * 1.56);
  }
  final Size size;
  late final bool portrait, compact;
  late final double diameter, radiusX, radiusY;
  late final Offset origin;

  Offset point(double step) {
    final angle = math.pi * 2 * step / places.length;
    return origin +
        Offset(math.sin(angle) * radiusX, -math.cos(angle) * radiusY);
  }
}

class VoyagePainter extends CustomPainter {
  VoyagePainter(this.chart);
  final ChartLayout chart;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = chart.diameter / 100;
    final line = Paint()
      ..color = const Color(0x77ffc45f)
      ..strokeWidth = unit
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = const Color(0xffffdb87);
    final halo = Paint()..color = const Color(0x7602242a);
    for (int i = 0; i < places.length; i++) {
      final a = chart.point(i.toDouble());
      canvas.drawLine(chart.origin, a, line..color = const Color(0x45ffdf92));
      final b = chart.point(i + 1.0);
      final mid = chart.point(i + .5);
      final control = mid * 2 - (a + b) * .5;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
      canvas.drawPath(path, line..color = const Color(0x50ffd075));
      final metric = path.computeMetrics().first;
      final count = (metric.length / (8 * unit)).round();
      for (int j = 0; j < count; j++) {
        final pos = metric
            .getTangentForOffset(j * metric.length / count)!
            .position;
        canvas.drawCircle(pos, unit * 2.6, halo);
        canvas.drawCircle(pos, unit * 1.85, dot);
      }
    }

    // Brass compass rose with eight principal and eight secondary points.
    final radius = math.min(chart.radiusX, chart.radiusY) * .46;
    canvas.save();
    canvas.translate(chart.origin.dx, chart.origin.dy);
    canvas.scale(radius / 100);
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xa42d9683), Color(0x00165b5b)],
      ).createShader(const Rect.fromLTWH(-145, -145, 290, 290));
    canvas.drawCircle(Offset.zero, 145, glow);
    canvas.drawCircle(
      Offset.zero,
      86,
      Paint()..color = const Color(0xbd04252a),
    );
    final brass = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke;
    for (final r in [65.0, 78.0, 84.0, 89.0]) {
      canvas.drawCircle(Offset.zero, r, brass..strokeWidth = r == 84 ? 2 : 0.7);
    }
    for (int j = 0; j < 80; j++) {
      canvas.drawLine(
        const Offset(0, -78),
        Offset(0, j % 5 == 0 ? -66 : -73),
        brass..strokeWidth = j % 5 == 0 ? 1.7 : .9,
      );
      canvas.rotate(math.pi / 40);
    }
    void point(double length, double width, Color left, Color right) {
      for (final side in [-1, 1]) {
        final face = Path()
          ..moveTo(0, -length)
          ..lineTo(width * side, -width * 1.6)
          ..lineTo(0, 0)
          ..close();
        canvas.drawPath(face, Paint()..color = side < 0 ? left : right);
        canvas.drawPath(face, brass..strokeWidth = .8);
      }
    }

    canvas.rotate(math.pi / 8);
    for (int i = 0; i < 8; i++) {
      point(64, 12, const Color(0xffcc9144), const Color(0xff095053));
      canvas.rotate(math.pi / 4);
    }
    canvas.rotate(-math.pi / 8);
    for (int i = 0; i < 8; i++) {
      point(
        i.isEven ? 104 : 85,
        13,
        const Color(0xffffedb0),
        const Color(0xffb7762b),
      );
      canvas.rotate(math.pi / 4);
    }
    canvas.drawCircle(Offset.zero, 13, Paint()..color = ink);
    canvas.drawCircle(Offset.zero, 12, brass..strokeWidth = 2);
    canvas.drawCircle(Offset.zero, 6, dot);
    canvas.restore();
  }

  @override
  bool shouldRepaint(VoyagePainter oldDelegate) =>
      oldDelegate.chart.size != chart.size;
}
