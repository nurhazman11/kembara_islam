import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'book/umayyah.dart';

class UmayyahMission extends StatefulWidget {
  const UmayyahMission({
    super.key,
    required this.progress,
    required this.onQuiz,
    required this.onNote,
    required this.onStep,
    this.onComplete,
  });
  final VoidCallback? onComplete;
  final BookProgress progress;
  final VoidCallback onQuiz, onNote, onStep;
  @override
  State<UmayyahMission> createState() => _MissionState();
}

class _MissionState extends State<UmayyahMission> {
  BookProgress get p => widget.progress;
  int? selected;
  String feedback = '';
  static const labels = ['Pokok', 'Bangunan', 'Sungai'];
  static const art = 'assets/book/mozek.webp';
  void next() {
    if (widget.onComplete != null) {
      widget.onComplete!();
      return;
    }
    widget.onStep();
    setState(() {
      feedback = '';
      selected = null;
      p.stage++;
    });
  }

  void findMotif(int i) {
    setState(() {
      feedback = p.found.add(i)
          ? '${labels[i]} ditemui!'
          : 'Sudah ditemui. Cari corak lain.';
    });
  }

  void tapArt(Offset point, Size size) {
    final x = point.dx / size.width, y = point.dy / size.height;
    if (y > .86 || (x > .795 && y > .32) || (x > .715 && y > .64)) {
      findMotif(2);
    } else if (x < .38 && (y < .57 || (x > .08 && x < .30))) {
      findMotif(0);
    } else if (x > .38 && x < .80 && y > .11 && y < .62) {
      findMotif(1);
    } else {
      setState(() => feedback = 'Cuba sentuh bahagian tengah corak.');
    }
  }

  Widget hunt() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Sentuh pokok, bangunan dan sungai pada mozek Rafi.'),
      const SizedBox(height: 12),
      AspectRatio(
        aspectRatio: 1.5,
        child: LayoutBuilder(
          builder: (context, c) => GestureDetector(
            key: const ValueKey('motifs'),
            onTapUp: (e) => tapArt(e.localPosition, c.biggest),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    art,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                for (final (i, align) in const [
                  Alignment(-.66, -.35),
                  Alignment(.15, -.32),
                  Alignment(.71, .48),
                ].indexed)
                  Align(
                    alignment: align,
                    child: Semantics(
                      button: true,
                      label: labels[i],
                      onTap: () => findMotif(i),
                      child: SizedBox.square(
                        dimension: 40,
                        child: p.found.contains(i)
                            ? const CircleAvatar(
                                backgroundColor: ink,
                                child: Icon(Icons.check, color: gold),
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          for (final (i, label) in labels.indexed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  p.found.contains(i)
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  size: 17,
                  color: ink,
                ),
                Text(' $label'),
              ],
            ),
        ],
      ),
      if (p.found.length == 3)
        FilledButton(
          onPressed: next,
          child: Text(
            widget.onComplete == null ? 'Sambung mozek' : 'Selesai CP 3',
          ),
        ),
    ],
  );

  void swap(int a, int b) {
    setState(() {
      final temp = p.tiles[a];
      p.tiles[a] = p.tiles[b];
      p.tiles[b] = temp;
      selected = null;
      feedback = p.tiles[1] == 1
          ? 'Cantik! Sungai sudah bersambung.'
          : 'Perhatikan aliran air di sebelah kanan.';
    });
  }

  Widget piece(int i) => ClipRect(
    child: FractionallySizedBox(
      widthFactor: 3,
      alignment: Alignment(p.tiles[i] - 1.0, 0),
      child: Image.asset(art, fit: BoxFit.fill, excludeFromSemantics: true),
    ),
  );

  Widget puzzle() {
    final solved = p.tiles[1] == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Pokok kekal di kiri. Seret satu cebisan ke atas yang lain atau tekan dua cebisan untuk bertukar tempat.',
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1.5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < 3; i++)
                Expanded(
                  child: i == 0 || solved
                      ? piece(i)
                      : LayoutBuilder(
                          builder: (context, c) => DragTarget<int>(
                            onWillAcceptWithDetails: (d) => d.data != i,
                            onAcceptWithDetails: (d) => swap(d.data, i),
                            builder: (context, over, _) => Draggable<int>(
                              data: i,
                              affinity: Axis.horizontal,
                              feedback: SizedBox.fromSize(
                                size: c.biggest,
                                child: piece(i),
                              ),
                              childWhenDragging: const ColoredBox(
                                color: Colors.black12,
                              ),
                              child: Semantics(
                                label: 'Cebisan ${i + 1}',
                                button: true,
                                child: GestureDetector(
                                  key: ValueKey('tile-$i'),
                                  onTap: () {
                                    if (selected != null && selected != i) {
                                      swap(selected!, i);
                                    } else {
                                      setState(
                                        () =>
                                            selected = selected == i ? null : i,
                                      );
                                    }
                                  },
                                  child: Container(
                                    foregroundDecoration: BoxDecoration(
                                      border: Border.all(
                                        width: over.isNotEmpty || selected == i
                                            ? 5
                                            : 1,
                                        color: over.isNotEmpty || selected == i
                                            ? ink
                                            : cream,
                                      ),
                                    ),
                                    child: piece(i),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
        if (solved)
          FilledButton(
            onPressed: next,
            child: Text(
              widget.onComplete == null ? 'Teka ibu kota' : 'Selesai CP 1',
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.onComplete != null
            ? const ['CARI TIGA CORAK', 'SUSUN MOZEK', 'TEKA IBU KOTA'][p.stage]
            : p.stage == 3
            ? 'COP PASPORT'
            : 'CABARAN ${p.stage + 1} / 3',
        style: const TextStyle(letterSpacing: 1.6, color: Color(0xff85511a)),
      ),
      const SizedBox(height: 7),
      Text(
        widget.onComplete != null && p.stage == 2
            ? 'Jejak ibu kota'
            : 'Rahsia Mozek Emas',
        style: heading.copyWith(color: ink, fontSize: 24),
      ),
      const SizedBox(height: 12),
      if (p.stage == 0) hunt(),
      if (p.stage == 1) puzzle(),
      if (p.stage == 2) ...[
        const Text(
          'Apakah ibu kota Kerajaan Umayyah pada zaman yang diterokai Rafi?',
        ),
        const SizedBox(height: 10),
        for (final city in ['Baghdad', 'Damsyik', 'Istanbul'])
          OutlinedButton(
            onPressed: () {
              if (city == 'Damsyik') {
                p.capitalCorrect = true;
                if (widget.onComplete == null) p.stamped = true;
                next();
              } else {
                setState(
                  () => feedback = 'Cuba lagi. Cari nama kota di Syria pada halaman pertama.',
                );
              }
            },
            child: Text(city),
          ),
      ],
      if (p.stage == 3) ...[
        const DamascusStamp(),
        const SizedBox(height: 12),
        const Text(
          'Syabas! Kamu memperoleh cop Damsyik. Ibu kota Kerajaan Umayyah ini terkenal dengan seni mozek di Masjid Agung.',
        ),
        FilledButton(
          onPressed: widget.onQuiz,
          child: const Text('Teruskan ke kuiz'),
        ),
        TextButton(
          onPressed: () {
            widget.onStep();
            setState(p.replayMission);
          },
          child: const Text('Main semula'),
        ),
      ],
      if (feedback.isNotEmpty)
        Semantics(
          liveRegion: true,
          child: Text(
            feedback,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      if (p.stage < 3)
        TextButton.icon(
          onPressed: widget.onNote,
          icon: const Icon(Icons.menu_book),
          label: const Text('Baca petunjuk'),
        ),
    ],
  );
}

class DamascusStamp extends StatelessWidget {
  const DamascusStamp({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Center(
      child: Transform.rotate(
        angle: -.10,
        child: Container(
          width: 148,
          height: 148,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: ink, width: 3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_rounded, size: 40, color: ink),
              Text(
                'DAMSYIK',
                style: heading.copyWith(color: ink, fontSize: 20),
              ),
              const Text('661–750 M'),
            ],
          ),
        ),
      ),
    ),
  );
}
