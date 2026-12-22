import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'city_challenges.dart';
import 'nile_diagram.dart';

class Experiment extends StatelessWidget {
  const Experiment({
    super.key,
    required this.task,
    required this.wrong,
    required this.answer,
  });
  final CityChallenge task;
  final int? wrong;
  final ValueChanged<int> answer;

  @override
  Widget build(BuildContext context) {
    final lamp = task.city == 6;
    final optics = task.city == 3;
    final entry = cityChapters[task.city]![task.cp - 1];
    final step = task.step;
    return Column(
      children: [
        const SizedBox(height: 14),
        Text(
          '${step + 1}/3   ${entry.hints[step]}',
          style: heading.copyWith(fontSize: 19, color: gold),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xff102933),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xff43605d)),
            ),
            child: AspectRatio(
              aspectRatio: 1.5,
              child: LayoutBuilder(
                builder: (_, c) {
                  final w = c.maxWidth, h = c.maxHeight;
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Semantics(
                          label: lamp
                              ? [
                                  ...lampBands[step]
                                      .take(lampBands[step].length - 1)
                                      .map((i) => entry.options[i]),
                                  'tanda soal',
                                ].join(', ')
                              : null,
                          child: CustomPaint(
                            painter: task.city >= 5
                                ? NileDiagram(task.city == 5, step)
                                : _ExperimentDiagram(optics, step),
                          ),
                        ),
                      ),
                      for (int i = 0; i < 3; i++)
                        Positioned(
                          left: optics ? w * .7 : w * (i + .06) / 3,
                          top: optics ? h * (i + .06) / 3 : h * .68,
                          width: w * .29,
                          height: h * .29,
                          child: FilledButton(
                            key: ValueKey('answer-$i'),
                            onPressed: () => answer(i),
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                              backgroundColor: wrong == i
                                  ? const Color(0xffffb59a)
                                  : cream,
                              foregroundColor: ink,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: lamp
                                ? FittedBox(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CustomPaint(
                                          size: const Size.square(24),
                                          painter: LampMotif(i),
                                        ),
                                        Text(entry.options[i]),
                                      ],
                                    ),
                                  )
                                : Text(
                                    entry.options[i],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ExperimentDiagram extends CustomPainter {
  _ExperimentDiagram(this.optics, this.step);
  final bool optics;
  final int step;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300);
    final p = Paint()..strokeCap = StrokeCap.round;
    void line(
      double x,
      double y,
      double a,
      double b,
      double width,
      Color color,
    ) {
      canvas.drawLine(
        Offset(x, y),
        Offset(a, b),
        p
          ..color = color
          ..strokeWidth = width,
      );
    }

    if (optics) {
      const wall = 116.0;
      final y = const [34.0, 166.0, 100.0][step];
      for (final side in [-1, 1]) {
        line(
          wall,
          100 + side * 6,
          wall,
          100 + side * 89,
          7,
          const Color(0xff66878a),
        );
      }
      for (int i = 0; i < 3; i++) {
        final level = 100 + (i - 1) * 66.0;
        line(202, level, 211, level, 3, mint);
      }
      line(30, y, wall, 100, 2.6, gold);
      for (int i = 1; i < 5; i++) {
        canvas.drawCircle(
          Offset(30, y),
          i * 6.0,
          p..color = const Color(0x25ffbf36),
        );
      }
      canvas.drawCircle(Offset(30, y), 7, p..color = gold);
      line(19, y + 9, 41, y + 9, 5, cream);
      line(30, y + 10, 30, y + 17, 4, cream);
      line(23, y + 19, 37, y + 19, 3, cream);
      canvas.drawCircle(const Offset(wall, 100), 3, p..color = gold);
    } else {
      // A common baseline and a fixed pole height allow direct comparison.
      const lengths = [
        [32.0, 9.0, -24.0],
        [-30.0, 22.0, 8.0],
        [6.0, -27.0, 36.0],
      ];
      for (int i = 0; i < 3; i++) {
        final x = 50.0 + i * 100, dx = lengths[step][i];
        line(x - 42, 108, x + 42, 108, 1, const Color(0xff497977));
        line(x, 108, x + dx, 108, 7, mint);
        line(x, 108, x, 50, 6, cream);
        final sun = Offset(x - dx * .5, 21);
        line(sun.dx, sun.dy, x + dx, 108, 1.4, gold);
        for (int j = 0; j < 8; j++) {
          final v = Offset.fromDirection(j * math.pi / 4);
          line(
            sun.dx + v.dx * 10,
            sun.dy + v.dy * 10,
            sun.dx + v.dx * 13,
            sun.dy + v.dy * 13,
            1.6,
            gold,
          );
        }
        canvas.drawCircle(sun, 7, p..color = gold);
      }
    }
  }

  @override
  bool shouldRepaint(_ExperimentDiagram old) =>
      old.step != step || old.optics != optics;
}
