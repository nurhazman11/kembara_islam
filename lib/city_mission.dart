import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'experiment.dart';
import 'city_challenges.dart';

Future<void> showProfiles(BuildContext context, int city) async {
  final people = profiles[city]!;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: ink,
      scrollable: true,
      title: Text(
        'Tokoh ${places[city].era}',
        style: heading.copyWith(fontSize: 20),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      content: SizedBox(
        width: 490,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final p in people)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xff15494c),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x558ad3bd)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: heading.copyWith(fontSize: 19, color: gold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p.field,
                      style: const TextStyle(
                        color: mint,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      p.work,
                      style: const TextStyle(
                        color: cream,
                        height: 1.4,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            const Text(
              'Peta ini menggabungkan beberapa zaman. Jarak dan bentuk bangunan disesuaikan untuk permainan. Rupa bangunan yang sudah hilang ialah tafsiran.',
              style: TextStyle(color: mint, fontSize: 14),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

class _ArchPainter extends CustomPainter {
  _ArchPainter(this.task);
  final CityChallenge task;
  @override
  void paint(Canvas c, Size size) {
    final u = size.width / 300;
    c.scale(u, u);
    final paint = Paint();
    c.drawRect(
      const Rect.fromLTWH(0, 0, 300, 296),
      paint..color = const Color(0xff502d28),
    );
    for (final x in [31.0, 269.0]) {
      c.drawRect(Rect.fromLTWH(x - 11, 135, 22, 161), paint..color = cream);
      for (final y in [131.0, 261.0, 287.0]) {
        c.drawRect(Rect.fromLTWH(x - 18, y, 36, 9), paint..color = gold);
      }
    }
    for (final y in [132.0, 262.0]) {
      for (int i = 0; i < task.total; i++) {
        final red = y == 132 ? i.isEven : task.red(i);
        final p = Offset(150, y);
        final a = math.pi * (1 + i / task.total), d = math.pi / task.total;
        final path = Path()
          ..arcTo(Rect.fromCircle(center: p, radius: 127), a, d, true)
          ..arcTo(Rect.fromCircle(center: p, radius: 82), a + d, -d, false)
          ..close();
        c.drawPath(
          path,
          paint
            ..style = PaintingStyle.fill
            ..color = red ? const Color(0xffcb4930) : cream,
        );
        c.drawPath(
          path,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..color = ink,
        );
        if (y == 262) {
          final text = TextPainter(
            text: TextSpan(
              text: '${i + 1}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: red ? cream : ink,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          text.paint(
            c,
            p +
                Offset.fromDirection(a + d / 2, 104) -
                Offset(text.width / 2, text.height / 2),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ArchPainter old) => true;
}

class CityMission extends StatefulWidget {
  const CityMission({super.key, required this.challenge, required this.replay});
  final CityChallenge challenge;
  final bool replay;
  @override
  State<CityMission> createState() => _CityMissionState();
}

class _CityMissionState extends State<CityMission> {
  CityChallenge get task => widget.challenge;
  int? wrong;
  int books = 1;
  Widget algebra() {
    final step = task.step;
    final count = step + 1;
    final extra = const [3, 2, 1][step], total = const [10, 12, 13][step];
    final sum = count * books + extra;
    final diff = sum - total;
    return Column(
      children: [
        const SizedBox(height: 12),
        Text(
          cityChapters[task.city]![task.cp - 1].hints[step],
          style: heading.copyWith(fontSize: 19, color: gold),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < count; i++)
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xff864726),
                  border: Border.all(color: gold, width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('$books', style: heading.copyWith(fontSize: 20)),
              ),
            Text(' + $extra', style: heading.copyWith(fontSize: 18)),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            diff == 0
                ? '$sum = $total · Seimbang!'
                : diff < 0
                ? '$sum buku · Kurang ${-diff}'
                : '$sum buku · Lebih $diff',
            style: const TextStyle(color: mint, fontSize: 17),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: books <= 1 ? null : () => setState(() => books--),
              icon: const Icon(Icons.remove_circle_outline),
              tooltip: 'Kurang satu buku',
            ),
            Flexible(
              child: Text(
                '$books buku setiap peti',
                textAlign: TextAlign.center,
                style: const TextStyle(color: cream),
              ),
            ),
            IconButton(
              onPressed: books >= 13 ? null : () => setState(() => books++),
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'Tambah satu buku',
            ),
          ],
        ),
        FilledButton(
          onPressed: diff != 0
              ? null
              : () => setState(() {
                  task.choose(
                    cityChapters[task.city]![task.cp - 1].options.indexOf(
                      '$books',
                    ),
                  );
                  books = 1;
                }),
          child: const Text('Sahkan kiraan'),
        ),
      ],
    );
  }

  Widget arches() => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: AspectRatio(
        aspectRatio: 300 / 296,
        child: LayoutBuilder(
          builder: (context, c) {
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _ArchPainter(task)),
                for (int i = 0; i < task.total; i++)
                  Positioned(
                    left:
                        c.maxWidth *
                            (150 +
                                105 * math.cos(math.pi * (1 + (i + .5) / 7))) /
                            300 -
                        22,
                    top:
                        c.maxWidth *
                            (262 +
                                105 * math.sin(math.pi * (1 + (i + .5) / 7))) /
                            300 -
                        22,
                    width: 44,
                    height: 44,
                    child: Semantics(
                      button: true,
                      label:
                          'Batu ${i + 1}, ${task.red(i) ? "merah" : "cerah"}',
                      child: GestureDetector(
                        key: ValueKey('arch-$i'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => task.flip(i)),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final city = places[task.city];
    final entry = cityChapters[task.city]![task.cp - 1];
    final last = task.cp == cityStops[task.city]!.length;
    final solved = task.solved;
    final compact = MediaQuery.sizeOf(context).width < 400;
    final feedback = wrong != null
        ? task.city != 7
              ? (task.cp == 4
                    ? 'Cuba lagi. Buka Tokoh untuk menyemak bidang kepakaran.'
                    : 'Cuba lagi. Baca semula petunjuk dalam cerita di atas.')
              : switch (task.cp) {
                  1 => 'Cuba lagi. Cari nama, tempat atau tahun dalam catatan pedagang.',
                  2 => 'Cuba lagi. Fikirkan fungsi bangunan sebelum dan selepas 1453.',
                  3 => 'Cuba lagi. Bezakan tugas pemerintah, arkitek dan pelukis peta.',
                  _ => 'Cuba lagi. Perang berakhir dahulu, diikuti kesultanan, republik dan akhirnya pemansuhan khilafah.',
                }
        : task.arches
        ? (solved
              ? 'Gerbang lengkap! Bata dan batu berselang warna di kedua-dua tingkat.'
              : '${task.correct} daripada 7 batu sepadan. Tekan nombor untuk tukar warna.')
        : task.mosaic
        ? (solved
              ? 'Corak lengkap! Inilah contoh motif bunga yang diilhamkan oleh jubin İznik.'
              : '${task.correct} daripada 4 jubin sudah betul.')
        : task.step > 0
        ? entry.facts[task.step - 1]
        : null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ink,
        foregroundColor: cream,
        leading: IconButton(
          tooltip: 'Kembali ke peta',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () => showProfiles(context, task.city),
            child: const Text('Tokoh'),
          ),
        ],
        titleSpacing: 0,
        title: Text(
          'CP ${task.cp} · ${cityStops[task.city]![task.cp - 1].site}',
          style: heading.copyWith(fontSize: compact ? 17 : 21),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 698),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 26,
                6,
                compact ? 14 : 26,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      for (int i = 0; i < task.total; i++)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            height: 5,
                            decoration: BoxDecoration(
                              color: i < task.correct
                                  ? gold
                                  : const Color(0xff266067),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    entry.era,
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.title,
                    style: heading.copyWith(fontSize: compact ? 23 : 29),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.story,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.46,
                      color: cream,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (!solved)
                    Text(
                      entry.prompt,
                      style: const TextStyle(
                        fontSize: 16,
                        color: mint,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (task.arches) ...[const SizedBox(height: 12), arches()],
                  if (task.algebra && !solved) algebra(),
                  if (task.experiment && !solved)
                    Experiment(
                      task: task,
                      wrong: wrong,
                      answer: (i) => setState(() {
                        wrong = task.choose(i) ? null : i;
                      }),
                    ),
                  if (task.mosaic) ...[
                    const SizedBox(height: 12),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 290),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Column(
                            children: [
                              for (var row = 0; row < 2; row++)
                                Expanded(
                                  child: Row(
                                    children: [
                                      for (var col = 0; col < 2; col++)
                                        Expanded(child: tile(row * 2 + col)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (feedback != null)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: wrong == null
                            ? const Color(0xff155651)
                            : const Color(0xff673529),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          feedback,
                          style: const TextStyle(
                            fontSize: 16,
                            color: cream,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  if (!task.mosaic &&
                      !task.arches &&
                      !task.algebra &&
                      !task.experiment &&
                      !solved) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${task.step + 1}/${task.total}   ${entry.hints[task.step]}',
                      style: heading.copyWith(fontSize: 19, color: gold),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (i, label) in entry.options.indexed)
                          if (!entry.order.take(task.step).contains(i))
                            FilledButton(
                              key: ValueKey('answer-$i'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(84, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: i == wrong
                                    ? const Color(0xffffc4ac)
                                    : cream,
                                foregroundColor: ink,
                              ),
                              onPressed: () => setState(() {
                                wrong = task.choose(i) ? null : i;
                              }),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ],
                  if (!task.mosaic && task.step > 0) ...[
                    const SizedBox(height: 12),
                    for (int j = 0; j < task.step; j++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: mint,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${entry.hints[j]} · ${entry.options[entry.order[j]]}',
                                style: const TextStyle(
                                  color: mint,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  if (solved) ...[
                    const SizedBox(height: 18),
                    if (last) ...[
                      const Icon(Icons.verified_rounded, size: 48, color: gold),
                      Text(
                        '${city.era} · ${city.years}',
                        textAlign: TextAlign.center,
                        style: heading.copyWith(fontSize: 20, color: gold),
                      ),
                      const SizedBox(height: 10),
                    ],
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: ink,
                        minimumSize: const Size(0, 52),
                      ),
                      icon: const Icon(Icons.done_rounded),
                      onPressed: () => Navigator.pop(context, true),
                      label: Text(
                        widget.replay
                            ? 'Kembali ke peta'
                            : last
                            ? 'Ambil cop ${city.city}'
                            : 'Selesai CP ${task.cp}',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget tile(int index) {
    final turns = task.turns(index);
    return Semantics(
      button: true,
      label: 'Jubin ${index + 1}, ${turns % 4 == 0 ? "betul" : "putar"}',
      child: GestureDetector(
        key: ValueKey('iznik-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: task.solved ? null : () => setState(() => task.rotate(index)),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: AnimatedRotation(
            turns: (turns + const [0, 1, 3, 2][index]) / 4,
            duration: const Duration(milliseconds: 185),
            child: const CustomPaint(painter: _Iznik(), size: Size.infinite),
          ),
        ),
      ),
    );
  }
}

// The base tile has a quarter rosette in its lower right corner.
class _Iznik extends CustomPainter {
  const _Iznik();
  @override
  void paint(Canvas canvas, Size size) {
    const navy = Color(0xff133e73),
        turquoise = Color(0xff038e97),
        red = Color(0xffbf4733);
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    final p = Paint();
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100), p..color = cream);
    canvas.drawPath(
      Path()
        ..moveTo(0, 100)
        ..lineTo(0, 0)
        ..lineTo(100, 0),
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = navy,
    );
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(10 + i * 14, 8),
        2,
        p
          ..style = PaintingStyle.fill
          ..color = turquoise,
      );
      canvas.drawCircle(Offset(8, 10 + i * 14), 2, p);
    }
    canvas.translate(100, 100);
    for (final radius in [89.0, 84.0, 43.0, 36.0]) {
      canvas.drawCircle(
        Offset.zero,
        radius,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = navy,
      );
    }
    for (int i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(-math.pi * i / 8);
      final petal = Path()
        ..moveTo(0, -39)
        ..quadraticBezierTo(-20, -55, 0, -81)
        ..quadraticBezierTo(20, -55, 0, -39);
      canvas.drawPath(
        petal,
        p
          ..style = PaintingStyle.fill
          ..color = i.isEven ? turquoise : red,
      );
      canvas.drawPath(
        petal,
        p
          ..style = PaintingStyle.stroke
          ..color = navy
          ..strokeWidth = 1.6,
      );
      canvas.drawLine(
        const Offset(0, -46),
        const Offset(0, -69),
        p..color = cream,
      );
      canvas.restore();
    }
    canvas.drawCircle(
      Offset.zero,
      33,
      p
        ..style = PaintingStyle.fill
        ..color = gold,
    );
    canvas.drawCircle(Offset.zero, 23, p..color = navy);
    canvas.drawCircle(Offset.zero, 12, p..color = red);
    canvas.drawCircle(Offset.zero, 6, p..color = cream);
  }

  @override
  bool shouldRepaint(_Iznik oldDelegate) => false;
}
