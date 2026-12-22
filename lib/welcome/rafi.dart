import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'lips.dart';

/// All parts are drawn in a 400 x 480 local coordinate system. The shoulders,
/// head and waving arm have separate pivots. Only the lips use the audio clock.
class RafiPainter extends CustomPainter {
  RafiPainter(this.idle, this.audioMs, this.reducedMotion)
    : super(repaint: Listenable.merge([idle, audioMs]));
  final Animation<double> idle;
  final ValueListenable<int> audioMs;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 480);
    _Rafi(canvas).draw(reducedMotion ? 0 : idle.value * 12, audioMs.value);
    canvas.restore();
  }

  @override
  bool shouldRepaint(RafiPainter old) =>
      old.reducedMotion != reducedMotion ||
      old.audioMs != audioMs ||
      old.idle != idle;
}

class _Rafi {
  _Rafi(this.c);
  final Canvas c;
  static const outline = 0xff35202a,
      leather = 0xff713531,
      dark = 0xff291c2a,
      tan = 0xffe3884d,
      honey = 0xffffc877,
      gold = 0xffffcb57,
      light = 0xffffedab,
      teal = 0xff079884,
      jade = 0xff045361,
      brown = 0xff994428,
      white = 0xfffffbef;
  static const skin = [0xffffd294, 0xffffb26c, 0xffe77c50];
  static const cloth = [0xff42dbc0, teal, 0xff006066];
  static const hide = [0xffdc8042, 0xffa4472a, 0xff6e302d];
  static const scarf = [0xffffbd39, 0xffff6b18, 0xffc83620];
  static const hair = [0xff7c3c28, 0xff49222a, 0xff23192a];

  Paint fill(int col) => Paint()..color = Color(col);
  Paint shade(Rect bounds, List<int> colors, {bool across = false}) =>
      Paint()
        ..shader = LinearGradient(
          begin: across ? Alignment.centerLeft : Alignment.topLeft,
          end: across ? Alignment.centerRight : Alignment.bottomRight,
          colors: colors.map(Color.new).toList(),
        ).createShader(bounds);
  Paint pen(int col, double width) => fill(col)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  void shape(Path path, Object color, [double w = 0, int edge = outline]) {
    c.drawPath(
      path,
      color is int ? fill(color) : shade(path.getBounds(), color as List<int>),
    );
    if (w > 0) c.drawPath(path, pen(edge, w));
  }

  void stroke(Path path, int color, double w) =>
      c.drawPath(path, pen(color, w));
  void line(double x, double y, double x2, double y2, int col, double w) =>
      c.drawLine(Offset(x, y), Offset(x2, y2), pen(col, w));
  void oval(
    double x,
    double y,
    double rx,
    double ry,
    Object color, [
    double w = 0,
    int edge = outline,
  ]) {
    final r = Rect.fromCenter(
      center: Offset(x, y),
      width: rx * 2,
      height: ry * 2,
    );
    c.drawOval(r, color is int ? fill(color) : shade(r, color as List<int>));
    if (w > 0) c.drawOval(r, pen(edge, w));
  }

  void box(
    double x,
    double y,
    double w,
    double h,
    double r,
    Object color, [
    double border = 0,
    int edge = outline,
  ]) {
    final rect = Rect.fromLTWH(x, y, w, h);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(r));
    c.drawRRect(
      rr,
      color is int ? fill(color) : shade(rect, color as List<int>),
    );
    if (border > 0) c.drawRRect(rr, pen(edge, border));
  }

  void around(double x, double y, double radians, VoidCallback draw) {
    c.save();
    c.translate(x, y);
    c.rotate(radians);
    c.translate(-x, -y);
    draw();
    c.restore();
  }

  void draw(double t, int ms) {
    final wave = t == 0
        ? 0.0
        : math.sin(t * 4.2) * .19 * (.7 + .3 * math.cos(t * math.pi / 3));
    final breathe = math.sin(t * math.pi * 2 / 3);
    final nod = ms > 0 && t != 0 ? math.sin(ms * .006) * .021 : 0.0;
    oval(195, 456, 118, 13, 0x36031a23);
    oval(195, 455, 84, 8, 0x52031820);
    feet();
    c.save();
    c.translate(0, breathe * 2.2);
    bag();
    wavingArm(wave);
    coat();
    neckerchief(breathe);
    around(190, 245, -.042 + .025 * math.sin(t * math.pi / 2) + nod, () {
      face(t, ms);
      hat();
    });
    c.restore();
  }

  void feet() {
    for (final side in [-1, 1]) {
      c.save();
      c.translate(194, 0);
      c.scale(side.toDouble(), 1);
      shape(
        Path()
          ..moveTo(-3, 350)
          ..lineTo(53, 350)
          ..quadraticBezierTo(64, 387, 50, 410)
          ..lineTo(11, 411)
          ..lineTo(-5, 373)
          ..close(),
        const [0xff70504a, 0xff392939],
        4,
      );
      stroke(
        Path()
          ..moveTo(30, 384)
          ..quadraticBezierTo(45, 390, 53, 384),
        0xff312433,
        4,
      );
      shape(
        Path()
          ..moveTo(9, 407)
          ..lineTo(53, 404)
          ..lineTo(56, 420)
          ..cubicTo(79, 420, 87, 434, 82, 448)
          ..quadraticBezierTo(54, 459, 12, 450)
          ..quadraticBezierTo(3, 434, 9, 407)
          ..close(),
        hide,
        4,
      );
      shape(
        Path()
          ..moveTo(8, 441)
          ..quadraticBezierTo(43, 448, 83, 439)
          ..lineTo(83, 449)
          ..quadraticBezierTo(55, 460, 10, 451)
          ..close(),
        0xff472231,
        3,
      );
      box(5, 397, 54, 19, 6, hide, 3);
      box(40, 399, 15, 13, 3, gold, 2);
      box(44, 402, 8, 7, 2, brown);
      stroke(
        Path()
          ..moveTo(55, 426)
          ..quadraticBezierTo(66, 425, 71, 431),
        0xffffaf64,
        3,
      );
      c.restore();
    }
  }

  void bag() {
    // Rolled chart and a leather pack.
    around(107, 284, -.3, () {
      box(79, 201, 36, 114, 12, const [light, 0xffffcf79, 0xffbe6231], 4);
      oval(97, 205, 18, 9, light, 3);
      oval(97, 205, 10, 4, 0xffb96230);
      oval(95, 206, 5, 2, honey);
      box(78, 225, 38, 13, 3, hide, 2);
    });
    box(79, 254, 185, 109, 25, hide, 5);
    box(72, 285, 46, 69, 13, hide, 4);
    box(70, 284, 48, 27, 9, 0xffe28439, 3);
    box(83, 299, 14, 22, 3, brown, 2);
    oval(90, 313, 3.5, 3.5, gold);
  }

  void wavingArm(double wave) {
    shape(
      Path()
        ..moveTo(228, 272)
        ..quadraticBezierTo(262, 254, 283, 277)
        ..lineTo(313, 250)
        ..lineTo(341, 284)
        ..quadraticBezierTo(287, 356, 254, 323)
        ..lineTo(219, 315)
        ..close(),
      cloth,
      4,
    );
    stroke(
      Path()
        ..moveTo(286, 281)
        ..quadraticBezierTo(283, 296, 274, 301),
      jade,
      4,
    );
    around(318, 276, wave + .14, () {
      // Open palm with four fingers and an opposed thumb.
      shape(
        Path()
          ..moveTo(303, 267)
          ..cubicTo(301, 250, 282, 232, 289, 225)
          ..cubicTo(297, 217, 303, 232, 308, 233)
          ..lineTo(303, 203)
          ..cubicTo(301, 191, 315, 188, 318, 201)
          ..lineTo(323, 219)
          ..lineTo(323, 190)
          ..cubicTo(323, 178, 339, 178, 339, 191)
          ..lineTo(338, 219)
          ..lineTo(345, 197)
          ..cubicTo(348, 186, 361, 190, 359, 202)
          ..lineTo(354, 225)
          ..lineTo(363, 212)
          ..cubicTo(370, 202, 380, 210, 376, 220)
          ..lineTo(359, 252)
          ..quadraticBezierTo(353, 267, 331, 277)
          ..close(),
        skin,
        3.7,
      );
      stroke(
        Path()
          ..moveTo(308, 233)
          ..quadraticBezierTo(327, 230, 330, 248),
        0xffc76043,
        3,
      );
      stroke(
        Path()
          ..moveTo(336, 225)
          ..quadraticBezierTo(344, 224, 349, 230),
        tan,
        2.5,
      );
      line(329, 192, 329, 210, 0xffffdfa5, 3);
      around(317, 272, .41, () {
        box(292, 258, 54, 29, 8, cloth, 4);
        box(295, 263, 48, 6, 2, gold);
        oval(336, 278, 3, 3, light);
      });
    });
  }

  void coat() {
    shape(
      Path()
        ..moveTo(146, 255)
        ..quadraticBezierTo(188, 233, 235, 253)
        ..quadraticBezierTo(265, 264, 255, 308)
        ..lineTo(263, 370)
        ..quadraticBezierTo(221, 385, 193, 373)
        ..quadraticBezierTo(154, 384, 120, 366)
        ..lineTo(132, 302)
        ..quadraticBezierTo(112, 271, 146, 255)
        ..close(),
      cloth,
      4,
    );
    shape(
      Path()
        ..moveTo(131, 301)
        ..quadraticBezierTo(158, 360, 255, 332)
        ..lineTo(261, 368)
        ..quadraticBezierTo(191, 379, 123, 365)
        ..close(),
      0x52003444,
    );
    box(187, 276, 11, 96, 4, jade);
    line(194, 299, 194, 368, 0xff80dfb9, 2);
    for (final y in [313.0, 329.0]) {
      oval(194, y, 4, 4, gold, 1.5);
    }
    for (final x in [153.0, 234.0]) {
      around(x, 275, x < 190 ? -.16 : .16, () {
        box(x - 10, 260, 20, 66, 8, hide, 3);
        box(x - 10, 300, 20, 10, 2, gold, 2);
      });
    }
    shape(
      Path()
        ..moveTo(130, 334)
        ..quadraticBezierTo(182, 349, 257, 334)
        ..lineTo(259, 351)
        ..quadraticBezierTo(187, 364, 126, 352)
        ..close(),
      hide,
      3,
    );
    box(177, 339, 33, 21, 4, gold, 2.5);
    box(183, 344, 21, 11, 2, leather);
    line(194, 349, 204, 349, gold, 3);
    around(250, 353, -.13, () {
      box(216, 327, 60, 51, 10, hide, 3);
      box(215, 325, 62, 26, 9, 0xffda7030, 3);
      box(240, 342, 13, 18, 3, gold, 2);
    });
    // Left hand grips the backpack strap.
    shape(
      Path()
        ..moveTo(137, 258)
        ..cubicTo(110, 251, 85, 312, 109, 331)
        ..quadraticBezierTo(127, 345, 157, 312)
        ..lineTo(135, 286)
        ..close(),
      cloth,
      4,
    );
    stroke(
      Path()
        ..moveTo(114, 301)
        ..lineTo(127, 290),
      jade,
      3,
    );
    around(134, 306, -.57, () {
      box(117, 293, 36, 25, 6, cloth, 3);
      line(119, 301, 151, 301, gold, 4);
    });
    shape(
      Path()
        ..moveTo(131, 286)
        ..quadraticBezierTo(129, 261, 148, 260)
        ..cubicTo(155, 258, 164, 264, 163, 269)
        ..cubicTo(178, 271, 174, 281, 170, 283)
        ..cubicTo(176, 291, 167, 301, 151, 301)
        ..close(),
      skin,
      3.5,
    );
    stroke(
      Path()
        ..moveTo(148, 267)
        ..quadraticBezierTo(148, 275, 160, 279),
      0xffbc5934,
      2.5,
    );
    line(159, 283, 170, 283, 0xffbb553b, 2);
    line(158, 290, 167, 290, 0xffbb553b, 2);
  }

  void neckerchief(double b) {
    around(204, 269, b * .042, () {
      shape(
        Path()
          ..moveTo(194, 273)
          ..quadraticBezierTo(213, 310, 249, 301)
          ..lineTo(237, 287)
          ..lineTo(249, 282)
          ..quadraticBezierTo(220, 280, 212, 258)
          ..close(),
        scarf,
        3,
      );
      line(208, 278, 231, 292, 0xffdd4520, 3);
    });
    shape(
      Path()
        ..moveTo(131, 234)
        ..quadraticBezierTo(192, 215, 253, 235)
        ..quadraticBezierTo(260, 257, 199, 285)
        ..quadraticBezierTo(136, 269, 131, 234)
        ..close(),
      scarf,
      4,
    );
    stroke(
      Path()
        ..moveTo(147, 248)
        ..quadraticBezierTo(170, 268, 192, 270),
      0xffffc63c,
      4,
    );
    oval(198, 277, 14, 13, gold, 3);
    oval(198, 277, 9, 9, jade);
    spark(198, 277, 7, light);
  }

  void spark(double x, double y, double r, int col) {
    final p = Path()..moveTo(x, y - r);
    for (int i = 0; i < 8; i++) {
      final a = (i + 1) * math.pi / 4, d = i.isEven ? r * .3 : r;
      p.lineTo(x + math.sin(a) * d, y - math.cos(a) * d);
    }
    shape(p..close(), col);
  }

  void face(double t, int ms) {
    final lips = lipsAt(ms);
    final tilt = math.sin(t * math.pi / 3);
    final blink = math.min(1.0, (t % 3.0 - 1.95).abs() / .106);
    oval(188, 151, 107, 93, hair, 5);
    for (final x in [88.0, 288.0]) {
      oval(x, 181, 23, 26, skin, 4);
      oval(x, 183, 12, 14, 0xffc25b43);
      oval(x, 190, 9, 9, 0xfffeac65);
    }
    final chin = 256 + lips.gap * .09;
    final head = Path()
      ..moveTo(93, 148)
      ..cubicTo(85, 77, 137, 62, 190, 61)
      ..cubicTo(266, 59, 293, 98, 286, 168)
      ..cubicTo(286, 187, 297, 202, 276, 225)
      ..cubicTo(259, 245, 224, chin, 190, chin)
      ..cubicTo(150, chin, 107, 240, 96, 215)
      ..cubicTo(86, 192, 96, 181, 93, 148)
      ..close();
    c.drawPath(
      head,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.17, -.02),
          radius: .61,
          colors: [Color(0xffffd89c), Color(0xffffb878), Color(0xffdc7546)],
        ).createShader(head.getBounds()),
    );
    c.drawPath(head, pen(outline, 4.5));
    c.save();
    c.clipPath(head);
    shape(
      Path()
        ..moveTo(77, 164)
        ..quadraticBezierTo(124, 154, 139, 125)
        ..quadraticBezierTo(201, 155, 245, 108)
        ..lineTo(289, 169)
        ..lineTo(300, 65)
        ..lineTo(65, 65)
        ..close(),
      0x44b44a29,
    );
    for (final x in [125.0, 253.0]) {
      final bounds = Rect.fromCenter(
        center: Offset(x, 205),
        width: 54,
        height: 30,
      );
      c.drawOval(
        bounds,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xadff6a58), Color(0x00ff6853)],
          ).createShader(bounds),
      );
      for (int j = 0; j < 3; j++) {
        oval(x - 7 + j * 7, 203 + (j % 2) * 4, 1.7, 1.5, 0xffc66541);
      }
    }
    c.restore();
    // Layered locks at the temples frame the eyebrows.
    shape(
      Path()
        ..moveTo(84, 154)
        ..quadraticBezierTo(76, 112, 107, 82)
        ..lineTo(273, 87)
        ..quadraticBezierTo(299, 122, 284, 170)
        ..lineTo(274, 179)
        ..quadraticBezierTo(275, 144, 255, 137)
        ..lineTo(261, 151)
        ..quadraticBezierTo(238, 141, 233, 112)
        ..quadraticBezierTo(214, 133, 163, 136)
        ..lineTo(179, 121)
        ..quadraticBezierTo(154, 137, 132, 131)
        ..quadraticBezierTo(130, 148, 107, 157)
        ..lineTo(111, 141)
        ..quadraticBezierTo(100, 157, 100, 179)
        ..quadraticBezierTo(88, 176, 84, 154)
        ..close(),
      hair,
      3,
    );
    for (final side in [-1, 1]) {
      final x = 189 + side * 45.5;
      c.save();
      c.translate(x, 173);
      c.scale(side.toDouble(), 1);
      final lift = tilt * 1.1 + (lips.gap * .09);
      shape(
        Path()
          ..moveTo(-22, -27 - lift)
          ..quadraticBezierTo(-3, -45 - lift, 21, -31 - lift)
          ..quadraticBezierTo(28, -26 - lift, 22, -27 - lift)
          ..quadraticBezierTo(1, -34 - lift, -16, -21 - lift)
          ..quadraticBezierTo(-25, -18 - lift, -22, -27 - lift)
          ..close(),
        0xff55252a,
      );
      if (blink < .22) {
        stroke(
          Path()
            ..moveTo(-20, 6)
            ..quadraticBezierTo(1, 14, 20, 4),
          dark,
          4.5,
        );
      } else {
        c.scale(1, blink);
        oval(0, 3, 22, 25, white);
        oval(-1.5 - side * 1.9, 2, 17, 23, const [
          dark,
          0xff6f3120,
          0xffe49138,
        ], 2.5);
        oval(-2 - side * 1.9, .5, 12, 17, dark);
        oval(-side * 7.0 - 2, -8, 6.4, 6.4, white);
        oval(side * 6.0 - 2, 10, 2.6, 2.6, white);
        stroke(
          Path()
            ..moveTo(-21, 1)
            ..cubicTo(-19, -28, 17, -32, 23, -3),
          dark,
          4.5,
        );
        stroke(
          Path()
            ..moveTo(9, 23)
            ..quadraticBezierTo(14, 22, 17, 18),
          brown,
          2,
        );
      }
      c.restore();
    }
    stroke(
      Path()
        ..moveTo(184, 198)
        ..quadraticBezierTo(189, 202, 195, 198),
      0xffbb593b,
      3,
    );
    oval(186, 194, 4, 2, 0xffffddaa);
    mouth(lips);
  }

  void mouth(Lips l) {
    final r = l.width / 2, h = l.gap, round = l.round;
    c.save();
    c.translate(189, 214);
    if (h < 1.2) {
      stroke(
        Path()
          ..moveTo(-r, 0)
          ..quadraticBezierTo(0, 14, r, 0),
        0xff602231,
        3.8,
      );
    } else {
      final y = 7 - round * 15;
      final mouth = Path()
        ..moveTo(-r, 0)
        ..cubicTo(-r * .95, y, r * .95, y, r, 0)
        ..cubicTo(
          r * (1 - round * .14),
          h * 1.3 + 6,
          -r * (1 - round * .14),
          h * 1.3 + 6,
          -r,
          0,
        )
        ..close();
      shape(mouth, 0xff5d1d31);
      c.save();
      c.clipPath(mouth);
      oval(0, h * 1.2 + 6, r * .84, h * .52, 0xffff786f);
      if (round < .7) {
        shape(
          Path()
            ..moveTo(-r * .9, -6)
            ..lineTo(r * .9, -6)
            ..lineTo(r * .79, 6)
            ..quadraticBezierTo(0, 13, -r * .79, 6)
            ..close(),
          white,
        );
      }
      c.restore();
      stroke(mouth, 0xff63252a, 2.5);
    }
    c.restore();
  }

  void hat() {
    oval(188, 107, 150, 32, const [0xffc9782b, 0xff783229, 0xff55232a], 5);
    shape(
      Path()
        ..moveTo(91, 96)
        ..cubicTo(98, 33, 118, 17, 154, 23)
        ..quadraticBezierTo(188, 32, 222, 23)
        ..cubicTo(267, 13, 280, 46, 286, 99)
        ..quadraticBezierTo(195, 126, 91, 96)
        ..close(),
      const [0xffffed97, 0xffffbe4a, 0xffd67a25],
      5,
    );
    shape(
      Path()
        ..moveTo(124, 38)
        ..quadraticBezierTo(158, 57, 216, 33)
        ..quadraticBezierTo(182, 65, 124, 38),
      0xffe18a2d,
    );
    stroke(
      Path()
        ..moveTo(123, 41)
        ..quadraticBezierTo(110, 57, 111, 73),
      light,
      5,
    );
    shape(
      Path()
        ..moveTo(96, 71)
        ..quadraticBezierTo(192, 91, 282, 68)
        ..lineTo(287, 98)
        ..quadraticBezierTo(185, 132, 91, 96)
        ..close(),
      hide,
      3,
    );
    stroke(
      Path()
        ..moveTo(100, 78)
        ..quadraticBezierTo(182, 96, 278, 76),
      0xfff69e4a,
      2.5,
    );
    shape(
      Path()
        ..moveTo(38, 98)
        ..cubicTo(40, 83, 76, 84, 116, 93)
        ..quadraticBezierTo(192, 108, 264, 93)
        ..cubicTo(300, 86, 333, 79, 338, 97)
        ..cubicTo(345, 127, 84, 144, 42, 111)
        ..quadraticBezierTo(37, 107, 38, 98)
        ..close(),
      const [0xffffe890, 0xffffc04a, 0xffdd7421],
      4,
    );
    stroke(
      Path()
        ..moveTo(46, 99)
        ..cubicTo(66, 84, 146, 119, 232, 104),
      light,
      4,
    );
    stroke(
      Path()
        ..moveTo(270, 98)
        ..lineTo(307, 92),
      light,
      3,
    );
    // A compass fastened to the leather hatband.
    oval(244, 87, 25, 25, 0xff8c3d24, 3);
    oval(244, 85, 23, 23, const [light, gold, 0xffe17720], 2);
    oval(244, 85, 17.5, 17.5, jade, 2);
    for (int i = 0; i < 8; i++) {
      around(
        244,
        85,
        i * math.pi / 4,
        () => line(244, 70, 244, 72, light, 1.5),
      );
    }
    around(244, 85, .54, () {
      shape(
        Path()
          ..moveTo(244, 68)
          ..lineTo(250, 85)
          ..lineTo(238, 85)
          ..close(),
        0xffff6032,
      );
      shape(
        Path()
          ..moveTo(244, 102)
          ..lineTo(250, 85)
          ..lineTo(238, 85)
          ..close(),
        white,
      );
      oval(244, 85, 3, 3, gold);
    });
  }
}
