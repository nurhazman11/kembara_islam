import 'package:material_ui/material_ui.dart';

import '../atlas.dart';

class PalaceTerrace extends StatelessWidget {
  const PalaceTerrace({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          portrait
              ? 'assets/welcome/damascus-tall.webp'
              : 'assets/welcome/damascus.webp',
          fit: BoxFit.fill,
          excludeFromSemantics: true,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x4D05162c),
                Color(0x00051d30),
                Color(0x15001922),
                Color(0x6b011d23),
              ],
              stops: [0, .32, .68, 1],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class AdventureTitle extends StatelessWidget {
  const AdventureTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final style = heading.copyWith(
      fontSize: 66,
      height: 1.17,
      letterSpacing: .2,
    );
    return Semantics(
      header: true,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                ExcludeSemantics(
                  child: Text(
                    'Jejak Khalifah',
                    style: style.copyWith(
                      color: null,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeJoin = StrokeJoin.round
                        ..strokeWidth = 4
                        ..color = const Color(0xff482615),
                      shadows: const [
                        Shadow(color: Color(0xff9d511b), offset: Offset(0, 4)),
                        Shadow(
                          color: Color(0xff051d28),
                          offset: Offset(0, 6),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                ),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xfffffbdd),
                      Color(0xffffe69e),
                      Color(0xfffcb042),
                    ],
                    stops: [.16, .54, .94],
                  ).createShader(bounds),
                  child: Text('Jejak Khalifah', style: style),
                ),
              ],
            ),
            const SizedBox(height: 7),
            const CustomPaint(size: Size(320, 24), painter: _Filigree()),
          ],
        ),
      ),
    );
  }
}

class _Filigree extends CustomPainter {
  const _Filigree();
  @override
  void paint(Canvas c, Size s) {
    c.translate(s.width / 2, s.height / 2);
    final p = Paint()..color = gold;
    for (final sign in [1.0, -1.0]) {
      c.save();
      c.scale(sign, 1);
      c.drawPath(
        Path()
          ..moveTo(28, -1.6)
          ..lineTo(160, 0)
          ..lineTo(28, 1.6)
          ..close(),
        p,
      );
      c.drawPath(
        Path()
          ..moveTo(13, 0)
          ..lineTo(20, -4)
          ..lineTo(27, 0)
          ..lineTo(20, 4)
          ..close(),
        p,
      );
      c.restore();
    }
    for (int i = 0; i < 2; i++) {
      c.drawRect(const Rect.fromLTRB(-7, -7, 7, 7), p);
      c.rotate(.785398);
    }
    c.drawCircle(Offset.zero, 3.4, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Filigree old) => false;
}
