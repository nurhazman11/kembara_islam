import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';

/// The last motif is hidden until the player restores the band.
const lampBands = [
  [0, 1, 0, 1, 0, 1],
  [1, 0, 2, 1, 0, 2],
  [2, 2, 0, 0, 2, 2, 0, 0],
];

class NileDiagram extends CustomPainter {
  NileDiagram(this.well, this.step);
  final bool well;
  final int step;

  static const water = Color(0xff4ce1df),
      night = Color(0xff102933),
      bronze = Color(0xffbd7540),
      blue = Color(0xff1c5279);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300);
    if (well) {
      _drawWell(canvas);
    } else {
      _drawLamp(canvas);
    }
  }

  void _drawWell(Canvas canvas) {
    final p = Paint()..strokeCap = StrokeCap.round;
    void rect(double x, double y, double w, double h, Color c) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          const Radius.circular(2),
        ),
        p..color = c,
      );
    }

    for (int j = 0; j < 8; j++) {
      for (int i = 0; i < 3; i++) {
        rect(
          6 + i * 15,
          44 + j * 11,
          14,
          10,
          j.isOdd ? bronze : const Color(0xffe7a266),
        );
        rect(
          156 + i * 15,
          44 + j * 11,
          14,
          10,
          j.isEven ? bronze : const Color(0xffe7a266),
        );
      }
    }
    rect(51, 120, 105, 11, water);
    rect(101, 80, 56, 6, cream);
    rect(101, 74, 55, 6, step >= 1 ? water : blue);
    rect(122, 37, 126, 7, cream);
    rect(122, 31, 126, 6, step >= 2 ? water : blue);
    rect(216, 50, 74, 36, bronze);
    rect(222, 50, 62, 29, blue);
    rect(230, 46, 4, 13, cream);
    rect(272, 46, 4, 13, cream);
    rect(225, 56, 53, 4, cream);
    rect(225, 64, 53, 4, cream);
    for (final (i, c) in [
      const Offset(78, 96),
      const Offset(128, 51),
    ].indexed) {
      final color = step > i ? water : gold;
      canvas.drawCircle(c, 23, p..color = night);
      for (int j = 0; j < 10; j++) {
        final a = j * math.pi / 5;
        final tip = c + Offset(math.cos(a), math.sin(a)) * 23;
        canvas.drawLine(
          c,
          tip,
          p
            ..color = bronze
            ..strokeWidth = 2,
        );
        canvas.drawCircle(tip, 4, p..color = color);
      }
      canvas.drawCircle(
        c,
        23,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = color,
      );
      canvas.drawCircle(
        c,
        5,
        p
          ..style = PaintingStyle.fill
          ..color = cream,
      );
    }
    for (final (pos, label) in [
      (const Offset(86, 4), 'Atas'),
      (const Offset(217, 6), 'Kolam'),
      (const Offset(100, 96), 'Bawah'),
    ]) {
      _text(canvas, pos, label, 14);
    }
  }

  void _text(Canvas canvas, Offset pos, String text, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: cream,
          fontSize: size,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
    tp.dispose();
  }

  void _drawLamp(Canvas canvas) {
    final p = Paint();
    for (final s in [-1, 1]) {
      for (int j = 0; j < 14; j++) {
        canvas.drawCircle(
          Offset(150 + s * (61 + j * 3), j * 5 + 2),
          2,
          p..color = gold,
        );
      }
    }
    final body = Path()
      ..moveTo(91, 9)
      ..lineTo(209, 9)
      ..lineTo(193, 40)
      ..cubicTo(246, 44, 270, 62, 260, 90)
      ..quadraticBezierTo(252, 111, 186, 115)
      ..lineTo(194, 128)
      ..lineTo(106, 128)
      ..lineTo(114, 115)
      ..quadraticBezierTo(48, 111, 40, 90)
      ..cubicTo(30, 62, 54, 44, 107, 40)
      ..close();
    canvas.drawPath(
      body,
      p
        ..shader = const LinearGradient(colors: [blue, water, blue])
            .createShader(const Rect.fromLTWH(36, 8, 228, 120)),
    );
    canvas.drawPath(
      body,
      p
        ..shader = null
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      const Rect.fromLTWH(26, 58, 248, 39),
      p
        ..style = PaintingStyle.fill
        ..color = night,
    );
    for (final y in [14.0, 37.0, 57.0, 97.0, 115.0]) {
      canvas.drawLine(
        Offset(22, y),
        Offset(280, y),
        p
          ..color = gold
          ..strokeWidth = 2,
      );
    }
    for (int i = 0; i < 5; i++) {
      motif(canvas, Offset(118 + i * 16, 26), 6, i % 2);
    }
    final band = lampBands[step];
    for (int i = 0; i < band.length; i++) {
      final c = Offset(
        150 + (i - (band.length - 1) / 2) * 210 / band.length,
        77,
      );
      if (i == band.length - 1) {
        canvas.drawCircle(c, 12, p..color = blue);
        _text(canvas, c - const Offset(5, 11), '?', 18);
      } else {
        motif(canvas, c, band.length > 6 ? 11 : 14, band[i]);
      }
    }
    canvas.restore();
  }

  static void motif(Canvas canvas, Offset center, double radius, int index) {
    final p = Paint()..color = [gold, const Color(0xffff8875), water][index];
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius);
    if (index == 1) {
      for (int i = 0; i < 6; i++) {
        canvas.drawCircle(const Offset(0, .61), .39, p);
        canvas.rotate(math.pi / 3);
      }
    } else {
      final path = Path()..moveTo(0, -1);
      final n = index == 0 ? 16 : 4;
      for (int j = 1; j < n; j++) {
        final a = j * 2 * math.pi / n, r = n == 16 && j.isOdd ? 0.52 : 1.0;
        path.lineTo(r * math.sin(a), -r * math.cos(a));
      }
      canvas.drawPath(path..close(), p);
    }
    canvas.drawCircle(Offset.zero, .26, p..color = night);
    canvas.restore();
  }

  @override
  bool shouldRepaint(NileDiagram old) => old.step != step || old.well != well;
}

class LampMotif extends CustomPainter {
  LampMotif(this.index);
  final int index;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2,
      Paint()..color = NileDiagram.night,
    );
    NileDiagram.motif(canvas, size.center(Offset.zero), size.width * .4, index);
  }

  @override
  bool shouldRepaint(LampMotif old) => old.index != index;
}
