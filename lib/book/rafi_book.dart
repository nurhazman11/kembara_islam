import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../atlas.dart';
import '../journey.dart';
import '../umayyah_mission.dart';
import 'reader.dart';
import 'umayyah.dart';

const bronze = Color(0xff87501c);
const paper = Color(0xfffff4d9);
const bodyInk = Color(0xff213d3d);
const mosaic = 'assets/book/mozek.webp';
const bookArt = 'assets/book/damsyik.webp';
const titleStyle = TextStyle(
  fontFamily: 'AtlasSerif',
  fontWeight: FontWeight.w700,
  fontSize: 24,
  color: ink,
  height: 1.2,
);

enum BookResult { completed, travel }

enum Section { notes, mission, quiz, references }

class RafiBook extends StatefulWidget {
  const RafiBook({
    super.key,
    required this.progress,
    this.initial = Section.notes,
    this.checkpoint,
    this.fromMap = false,
    this.replay = false,
  });
  final BookProgress progress;
  final Section initial;
  final int? checkpoint;
  final bool fromMap, replay;
  @override
  State<RafiBook> createState() => _RafiBookState();
}

class _RafiBookState extends State<RafiBook> with WidgetsBindingObserver {
  late Section section = widget.initial;
  int? get cp => widget.checkpoint;
  BookProgress get data => widget.progress;
  late final reader = MalayReader(finish, unavailable);
  bool playing = false;
  bool forward = true;
  double drag = 0;
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    reader.stop();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && playing) stop();
  }

  void finish() {
    if (mounted) setState(() => playing = false);
  }

  void stop() {
    reader.stop();
    finish();
  }

  void unavailable() {
    if (!mounted) return;
    finish();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Suara Bahasa Melayu tidak tersedia. Aktifkan suara Melayu pada peranti atau pelayar untuk mendengar nota.',
          ),
        ),
      );
  }

  void speak() {
    if (playing) {
      stop();
      return;
    }
    setState(() => playing = true);
    reader.start(lessons[data.page].narration(data.detailed));
  }

  void change(Section dest, {int? page}) {
    stop();
    if (dest == Section.mission && cp == null && widget.fromMap) {
      Navigator.pop(context, BookResult.travel);
      return;
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      if (page != null) {
        forward = page > data.page;
        data.page = page;
      }
      section = dest;
    });
  }

  void turn(int delta) {
    final next = data.page + delta;
    if (next < 0 || next >= lessons.length) return;
    change(Section.notes, page: next);
  }

  Future<void> source(int i) async {
    stop();
    final uri = Uri.parse(sources[i].url);
    try {
      if (await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      )) {
        return;
      }
    } catch (_) {
      /* A readable URL is offered if no browser is installed. */
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pautan rujukan'),
        content: SelectableText(uri.toString()),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: uri.toString()));
              Navigator.pop(ctx);
            },
            child: const Text('Salin pautan'),
          ),
        ],
      ),
    );
  }

  Widget references(Iterable<int> ids) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final i in ids)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            sources[i].title,
            style: const TextStyle(
              fontSize: 14,
              color: ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            sources[i].publisher,
            style: const TextStyle(fontSize: 12, color: bronze),
          ),
          trailing: const Icon(Icons.open_in_new_rounded, size: 19, color: ink),
          onTap: () => source(i),
        ),
    ],
  );

  Widget pageView(int index) {
    final lesson = lessons[index];
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: index == 4 || MediaQuery.sizeOf(context).width >= 780
            ? 1.5
            : 2.00,
        child: index == 4
            ? Image.asset(
                mosaic,
                fit: BoxFit.cover,
                semanticLabel:
                    'Mozek permainan dengan pokok, bangunan dan sungai',
              )
            : FractionallySizedBox(
                alignment: Alignment(index.isEven ? -1 : 1, index < 2 ? -1 : 1),
                widthFactor: 2,
                heightFactor: 2,
                child: Image.asset(
                  bookArt,
                  fit: BoxFit.fitWidth,
                  alignment: Alignment(0, index < 2 ? -.5 : .5),
                  semanticLabel: const [
                    'Rafi melihat kota Damsyik',
                    'Kafilah di pintu kota',
                    'Pena dan gulungan surat',
                    'Halaman masjid',
                  ][index],
                ),
              ),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          lesson.topic.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: bronze,
            fontSize: 12,
            letterSpacing: 1.7,
          ),
        ),
        const SizedBox(height: 6),
        Text(lesson.title, style: titleStyle),
        const SizedBox(height: 10),
        Text(lesson.intro),
        const SizedBox(height: 10),
        for (final (label, fact) in lesson.facts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label  ',
                    style: const TextStyle(
                      color: bronze,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: fact),
                ],
              ),
            ),
          ),
        if (data.detailed) ...[
          const Divider(color: Color(0x4085501b), height: 25),
          Text(lesson.more),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xffdeebe0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Rafi  ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: lesson.prompt),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Sumber halaman ini',
          style: TextStyle(fontWeight: FontWeight.bold, color: ink),
        ),
        references(lesson.refs),
      ],
    );
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 740 && c.maxHeight > 315;
        final art = Column(
          children: [
            image,
            const SizedBox(height: 5),
            Text(
              index == 4
                  ? 'Mozek rekaan untuk permainan'
                  : 'Ilustrasi pengembaraan Rafi',
              style: const TextStyle(fontSize: 12, color: bronze),
            ),
          ],
        );
        return SingleChildScrollView(
          key: ValueKey('read-$index-${data.detailed}'),
          padding: const EdgeInsets.fromLTRB(19, 14, 19, 18),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: art),
                    const SizedBox(width: 25),
                    Expanded(flex: 5, child: text),
                  ],
                )
              : Column(children: [art, const SizedBox(height: 12), text]),
        );
      },
    );
  }

  Widget notes() {
    final last = data.page == lessons.length - 1;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final choice in [false, true])
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: ink,
                      backgroundColor: data.detailed == choice
                          ? const Color(0xfff2d599)
                          : null,
                    ),
                    onPressed: () {
                      stop();
                      setState(() => data.detailed = choice);
                    },
                    icon: Icon(
                      data.detailed == choice
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 16,
                    ),
                    label: Text(choice ? 'Terperinci' : 'Mudah'),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onHorizontalDragStart: (_) => drag = 0,
            onHorizontalDragUpdate: (d) => drag += d.delta.dx,
            onHorizontalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0).abs() > 350 || drag.abs() > 42) {
                turn(drag < 0 ? 1 : -1);
              }
            },
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => AnimatedBuilder(
                  animation: animation,
                  child: child,
                  builder: (_, content) {
                    final entering =
                        animation.status != AnimationStatus.reverse;
                    final left = entering == forward;
                    return Opacity(
                      opacity: animation.value,
                      child: Transform(
                        alignment: left
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .0009)
                          ..rotateY(
                            (left ? 1 : -1) * (1 - animation.value) * 1.25,
                          ),
                        child: content,
                      ),
                    );
                  },
                ),
                child: KeyedSubtree(
                  key: ValueKey(data.page),
                  child: pageView(data.page),
                ),
              ),
            ),
          ),
        ),
        const Divider(height: 1, color: Color(0x5585501b)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Halaman sebelumnya',
                color: ink,
                disabledColor: Colors.black26,
                onPressed: data.page == 0 ? null : () => turn(-1),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Text(
                '${data.page + 1} / ${lessons.length}',
                style: const TextStyle(
                  color: bronze,
                  fontWeight: FontWeight.bold,
                ),
              ),
              FilledButton(
                onPressed: last
                    ? () => change(
                        cp == stops.length ? Section.quiz : Section.mission,
                      )
                    : () => turn(1),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(
                  !last
                      ? 'Selak'
                      : cp == stops.length
                      ? 'Kuiz'
                      : cp == 2
                      ? 'Jawab'
                      : cp == null
                      ? 'Mula misi'
                      : 'Misi',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget quiz() {
    final i = data.question;
    if (i == questions.length) {
      return Column(
        children: [
          if (cp == stops.length && data.score >= passingScore)
            const DamascusStamp()
          else
            const Icon(
              Icons.workspace_premium_rounded,
              size: 62,
              color: bronze,
            ),
          Text('Skor ${data.score} / ${questions.length}', style: titleStyle),
          if (cp == stops.length)
            if (data.score >= passingScore)
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, BookResult.completed),
                icon: const Icon(Icons.verified),
                label: Text(
                  widget.replay ? 'Kembali ke Damsyik' : 'Ambil cop Damsyik',
                ),
              )
            else
              const Text(
                'Perlu $passingScore jawapan betul untuk mendapat cop Damsyik. Cuba lagi!',
                textAlign: TextAlign.center,
              ),
          const SizedBox(height: 14),
          Text(
            data.score == questions.length
                ? 'Syabas! Semua jawapan betul.'
                : 'Tekan soalan untuk mengulang kaji nota.',
          ),
          for (final (n, q) in questions.indexed)
            ListTile(
              onTap: () => change(Section.notes, page: q.page),
              leading: Icon(
                data.answers[n] == q.answer
                    ? Icons.check_circle
                    : Icons.refresh,
                color: ink,
              ),
              title: Text(
                q.text,
                style: const TextStyle(color: ink, fontSize: 14),
              ),
            ),
          if (cp != stops.length || data.score < passingScore)
            FilledButton(
              onPressed: () {
                scroll.jumpTo(0);
                setState(data.replayQuiz);
              },
              child: const Text('Cuba lagi'),
            ),
        ],
      );
    }
    final q = questions[i];
    final answered = data.answers.length > i;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'SOALAN ${i + 1} / ${questions.length}',
          style: const TextStyle(color: bronze, letterSpacing: 1.5),
        ),
        const SizedBox(height: 12),
        if (cp == stops.length && !widget.replay)
          const Text(
            'Jawab sekurang-kurangnya $passingScore soalan dengan betul untuk mendapat cop Damsyik.',
          ),
        Text(q.text, style: titleStyle),
        const SizedBox(height: 18),
        for (final (n, choice) in q.choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                disabledForegroundColor: ink,
                minimumSize: const Size(48, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: const BorderSide(color: Color(0xffbfa578)),
                backgroundColor: answered && n == q.answer
                    ? const Color(0xffb9e1c9)
                    : answered && data.answers[i] == n
                    ? const Color(0xffffd3bb)
                    : Colors.white54,
              ),
              onPressed: answered
                  ? null
                  : () => setState(() => data.answers.add(n)),
              child: Text(choice),
            ),
          ),
        if (answered) ...[
          Text(
            data.answers[i] == q.answer
                ? 'Betul!'
                : 'Jawapan yang betul ialah ${q.choices[q.answer]}.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(q.reason),
          TextButton(
            onPressed: () => change(Section.notes, page: q.page),
            child: const Text('Semak nota'),
          ),
          FilledButton(
            onPressed: () {
              scroll.jumpTo(0);
              setState(() => data.question++);
            },
            child: Text(
              i + 1 == questions.length ? 'Lihat skor' : 'Soalan seterusnya',
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 500;
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: ink)
          .copyWith(primary: ink, onPrimary: cream, surface: paper),
      fontFamily: 'AtlasSans',
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              children: [
                SizedBox(
                  height: small ? 46 : 62,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Kembali ke peta',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: FittedBox(
                          alignment: Alignment.centerLeft,
                          fit: BoxFit.scaleDown,
                          child: Text(
                            cp == null
                                ? 'Buku Rafi · Umayyah'
                                : 'CP $cp · ${stops[cp! - 1].site}',
                            style: heading.copyWith(fontSize: 20),
                          ),
                        ),
                      ),
                      if (section == Section.notes)
                        TextButton.icon(
                          onPressed: speak,
                          icon: Icon(
                            playing
                                ? Icons.stop_circle_outlined
                                : Icons.volume_up_outlined,
                          ),
                          label: Text(playing ? 'Henti' : 'Dengar'),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xffc8954d),
                        width: 2,
                      ),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xffdbbc83),
                          paper,
                          Color(0xfffffaeb),
                          paper,
                        ],
                        stops: [0, .035, .35, 1],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xffaf864b),
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Theme(
                      data: theme,
                      child: Material(
                        color: Colors.transparent,
                        child: DefaultTextStyle(
                          style: const TextStyle(
                            fontFamily: 'AtlasSans',
                            color: bodyInk,
                            fontSize: 16,
                            height: 1.42,
                          ),
                          child: section == Section.notes
                              ? notes()
                              : SingleChildScrollView(
                                  controller: scroll,
                                  padding: const EdgeInsets.all(20),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 540,
                                      ),
                                      child: switch (section) {
                                        Section.mission => UmayyahMission(
                                          progress: data,
                                          onComplete: cp == null
                                              ? null
                                              : () => Navigator.pop(
                                                  context,
                                                  BookResult.completed,
                                                ),
                                          onQuiz: () => change(Section.quiz),
                                          onNote: () => change(
                                            Section.notes,
                                            page: data.stage == 2 ? 0 : 4,
                                          ),
                                          onStep: () => scroll.jumpTo(0),
                                        ),
                                        Section.quiz => quiz(),
                                        _ => Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Rujukan sejarah',
                                              style: titleStyle,
                                            ),
                                            const SizedBox(height: 10),
                                            const Text(
                                              'Tekan tajuk untuk membuka sumber dalam talian. Ilustrasi dan mozek permainan ialah rekaan pembelajaran.',
                                            ),
                                            references(
                                              Iterable.generate(sources.length),
                                            ),
                                          ],
                                        ),
                                      },
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    for (final (i, item) in const [
                      (Icons.menu_book_rounded, 'Nota'),
                      (Icons.explore_outlined, 'Misi'),
                      (Icons.quiz_outlined, 'Kuiz'),
                      (Icons.library_books_outlined, 'Rujukan'),
                    ].indexed)
                      if (cp == null ||
                          i == 0 ||
                          i == 3 ||
                          (i == 1 && cp != stops.length) ||
                          (i == 2 && cp == stops.length))
                        Expanded(
                          child: Semantics(
                            selected: section.index == i,
                            child: TextButton(
                              onPressed: () => change(Section.values[i]),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                foregroundColor: section.index == i
                                    ? gold
                                    : mint,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!small) Icon(item.$1, size: 22),
                                  FittedBox(
                                    child: Text(
                                      i == 1 && cp == 2
                                          ? 'Jawab'
                                          : i == 1 &&
                                                cp == null &&
                                                widget.fromMap
                                          ? 'Laluan'
                                          : i == 2 &&
                                                cp == null &&
                                                widget.fromMap
                                          ? 'Latihan'
                                          : item.$2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
