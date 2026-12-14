import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'chart.dart';
import 'book/umayyah.dart';
import 'explore.dart';
import 'journey.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(KembaraApp(journey: await JourneyProgress.load()));
}

class KembaraApp extends StatelessWidget {
  const KembaraApp({super.key, this.journey});
  final JourneyProgress? journey;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Jejak Khalifah',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'AtlasSans',
      colorScheme: ColorScheme.fromSeed(
        seedColor: gold,
        brightness: Brightness.dark,
      ).copyWith(primary: gold, surface: ink, onSurface: cream),
      scaffoldBackgroundColor: ink,
      iconTheme: const IconThemeData(color: gold),
    ),
    home: AtlasPage(journey: journey),
  );
}

class AtlasPage extends StatefulWidget {
  const AtlasPage({super.key, this.journey});
  final JourneyProgress? journey;
  @override
  State<AtlasPage> createState() => _AtlasPageState();
}

class _AtlasPageState extends State<AtlasPage> {
  final book = BookProgress();
  late final journey = widget.journey ?? JourneyProgress();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, c) => _Voyage(
          key: ValueKey(c.biggest),
          book: book,
          journey: journey,
          chart: ChartLayout(c.biggest),
        ),
      ),
    ),
  );
}

class _Voyage extends StatefulWidget {
  const _Voyage({
    super.key,
    required this.chart,
    required this.book,
    required this.journey,
  });
  final JourneyProgress journey;
  final BookProgress book;
  final ChartLayout chart;
  @override
  State<_Voyage> createState() => _VoyageState();
}

class _VoyageState extends State<_Voyage> with SingleTickerProviderStateMixin {
  final camera = TransformationController();
  late final AnimationController flight = AnimationController(vsync: this);
  late Matrix4 from, to;
  bool entering = false;
  ChartLayout get chart => widget.chart;

  @override
  void initState() {
    super.initState();
    flight.addListener(() {
      final t = Curves.easeInOutCubic.transform(flight.value);
      final a = from.getTranslation(), b = to.getTranslation();
      final zoom = from.entry(0, 0) * (1 - t) + to.entry(0, 0) * t;
      camera.value = Matrix4.identity()
        ..translateByDouble(
          a.x * (1 - t) + b.x * t,
          a.y * (1 - t) + b.y * t,
          0,
          1,
        )
        ..scaleByDouble(zoom, zoom, 1, 1);
    });
  }

  @override
  void dispose() {
    flight.dispose();
    camera.dispose();
    super.dispose();
  }

  Matrix4 focused(Offset point, double scale) {
    final view = chart.size;
    final delta = view.center(Offset.zero) - point * scale;
    return Matrix4.identity()
      ..translateByDouble(
        delta.dx.clamp(view.width * (1 - scale), 0.0),
        delta.dy.clamp(view.height * (1 - scale), 0.0),
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Future<void> travel(Matrix4 goal, int ms) async {
    from = camera.value.clone();
    to = goal;
    flight.duration = Duration(milliseconds: ms);
    await flight.forward(from: 0).orCancel;
  }

  Future<void> zoom(double factor) async {
    if (entering) return;
    final scale = (camera.value.entry(0, 0) * factor).clamp(1.0, 6.0);
    final center = camera.toScene(chart.size.center(Offset.zero));
    try {
      await travel(focused(center, scale), 320);
    } on TickerCanceled {
      return;
    }
  }

  Future<void> visit(int index) async {
    if (entering) return;
    if (index == 1 && !widget.journey.unlocked) {
      final start = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Baghdad masih terkunci'),
          content: Text(
            'Selesaikan empat hentian di Damsyik dan dapatkan sekurang-kurangnya $passingScore/5 dalam kuiz akhir.\n\n${widget.journey.done} daripada 4 hentian selesai.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Teroka Damsyik'),
            ),
          ],
        ),
      );
      if (mounted && start == true) await visit(0);
      return;
    }
    setState(() => entering = true);
    flight.stop();
    try {
      // Start WebGL on the first frame. The 3D camera handles the arrival.
      await Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: const Duration(milliseconds: 180),
          pageBuilder: (_, _, _) => ExplorePage(
            index: index,
            book: widget.book,
            journey: widget.journey,
          ),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
      if (mounted) camera.value = Matrix4.identity();
    } finally {
      if (mounted) setState(() => entering = false);
    }
  }

  void help() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Cara meneroka', style: heading),
      scrollable: true,
      content: const Text(
        'Pilih Umayyah dan tekan Mula. Bantu Rafi selesaikan empat hentian untuk membuka Baghdad. Enam bandar lain boleh diteroka pada bila-bila masa.\n\n'
        'Cubit atau gunakan roda tetikus untuk zum. Seret atlas selepas zum masuk. Tekan ikon sasaran untuk melihat semua peta semula.\n\n'
        'Di Damsyik, tekan tanda ? untuk petunjuk. Dalam bandar 3D, seret untuk memutar dan tekan nama tempat untuk mendekat. Pilih “Peta asal” untuk melihat ilustrasi penuh.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Faham'),
        ),
      ],
    ),
  );

  Widget controls() {
    final compact = chart.compact && !chart.portrait;
    Widget button(String label, IconData icon, VoidCallback tap) => IconButton(
      tooltip: label,
      onPressed: tap,
      color: gold,
      icon: Icon(icon, size: 23),
      constraints: const BoxConstraints(minWidth: 46, minHeight: 46),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xed062a2c),
        borderRadius: BorderRadius.circular(38),
        border: Border.all(color: const Color(0xffc19a57)),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 12)],
      ),
      child: Flex(
        direction: compact ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        children: [
          button('Zum keluar atlas', Icons.remove, () => zoom(1 / 1.45)),
          button('Lihat semua peta', Icons.center_focus_strong, () => zoom(0)),
          button('Zum masuk atlas', Icons.add, () => zoom(1.45)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = chart.diameter;
    final compact = chart.compact;
    final portrait = chart.portrait;
    final w = chart.size.width;
    return AbsorbPointer(
      absorbing: entering,
      child: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            key: const ValueKey('atlas-view'),
            transformationController: camera,
            minScale: 1,
            maxScale: 6,
            onInteractionStart: (_) => flight.stop(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  portrait
                      ? 'assets/atlas/sea_tall.webp'
                      : 'assets/atlas/sea.webp',
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
                RepaintBoundary(
                  child: CustomPaint(painter: VoyagePainter(chart)),
                ),
                for (int i = 0; i < places.length; i++)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: chart.point(i.toDouble()),
                      width: d * 1.24,
                      height: d * 1.36,
                    ),
                    child: _Port(
                      index: i,
                      locked: i == 1 && !widget.journey.unlocked,
                      diameter: d,
                      onTap: () => visit(i),
                    ),
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: ValueListenableBuilder<Matrix4>(
              valueListenable: camera,
              builder: (context, matrix, title) => AnimatedOpacity(
                opacity: entering || matrix.entry(0, 0) > 1.02 ? 0 : 1,
                duration: const Duration(milliseconds: 140),
                child: title,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: compact ? 2 : chart.size.height * .023,
                  ),
                  child: SizedBox(
                    width: w * .65,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Text(
                            'Jejak Khalifah',
                            style: heading.copyWith(
                              color: const Color(0xffffe1a3),
                              fontSize: compact
                                  ? 24
                                  : math.min(42.0, chart.size.height * .047),
                              shadows: const [
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 9,
                                  offset: Offset(1, 3),
                                ),
                              ],
                            ),
                          ),
                          if (!compact)
                            Text(
                              'Pilih kerajaan untuk diteroka',
                              style: TextStyle(
                                color: cream,
                                fontSize: w < 550 ? 14 : 16,
                                shadows: const [
                                  Shadow(color: Colors.black, blurRadius: 6),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: compact ? 8 : 14,
            top: compact ? 6 : 18,
            child: AnimatedOpacity(
              opacity: entering ? 0 : 1,
              duration: const Duration(milliseconds: 160),
              child: IconButton.filled(
                tooltip: 'Cara meneroka',
                onPressed: help,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xdb082c30),
                  foregroundColor: gold,
                  side: const BorderSide(color: Color(0xffc19a57)),
                ),
                icon: const Icon(Icons.question_mark_rounded, size: 21),
              ),
            ),
          ),
          Positioned(
            right: portrait
                ? null
                : compact
                ? 10
                : 24,
            left: portrait ? 0 : null,
            width: portrait ? w : null,
            bottom: portrait
                ? chart.size.height * .047
                : compact
                ? 12
                : 24,
            child: AnimatedOpacity(
              opacity: entering ? 0 : 1,
              duration: const Duration(milliseconds: 160),
              child: Center(child: controls()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Port extends StatefulWidget {
  const _Port({
    required this.index,
    required this.locked,
    required this.diameter,
    required this.onTap,
  });
  final int index;
  final bool locked;
  final double diameter;
  final VoidCallback onTap;
  @override
  State<_Port> createState() => _PortState();
}

class _PortState extends State<_Port> {
  bool active = false;
  @override
  Widget build(BuildContext context) {
    final i = widget.index;
    final d = widget.diameter;
    final p = places[i];
    final long = i == 2;
    final font = math.min(19.0, d * .151);
    return Semantics(
      button: true,
      label:
          '${i + 1}. ${p.era}, ${p.city}${widget.locked ? ', terkunci' : ''}',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (b) => setState(() => active = b),
        onShowFocusHighlight: (b) => setState(() => active = b),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          key: ValueKey('map-$i'),
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: active ? 1.06 : 1,
            duration: const Duration(milliseconds: 160),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: d,
                  height: d,
                  padding: EdgeInsets.all(d * .038),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xffffefae),
                        Color(0xffa8601d),
                        Color(0xffffe8a4),
                        Color(0xffcf8a32),
                      ],
                    ),
                    boxShadow: [
                      const BoxShadow(
                        color: Colors.black87,
                        blurRadius: 8,
                        offset: Offset(0, 5),
                      ),
                      if (active) const BoxShadow(color: gold, blurRadius: 15),
                    ],
                  ),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: ink,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(d * .018),
                      child: ClipOval(child: MapArt(i, thumbnail: true)),
                    ),
                  ),
                ),
                Positioned(
                  top: d * .068,
                  child: Container(
                    width: d * .25,
                    height: d * .25,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xffffde8f),
                      border: Border.all(
                        color: const Color(0xff814918),
                        width: 1.4,
                      ),
                    ),
                    child: FittedBox(
                      child: widget.locked
                          ? Icon(Icons.lock, color: ink, size: d * .15)
                          : Text(
                              '${i + 1}',
                              style: heading.copyWith(
                                height: 1.1,
                                fontSize: d * .16,
                                color: ink,
                              ),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  top: d * (long ? .92 : 1.027),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: d * 1.22,
                      maxHeight: d * (long ? .43 : .32),
                    ),
                    padding: EdgeInsets.symmetric(
                      vertical: d * .032,
                      horizontal: d * .072,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff082e32),
                      borderRadius: BorderRadius.circular(d * .085),
                      border: Border.all(color: gold, width: 1.1),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        long ? 'Umayyah\nAndalusia' : p.era,
                        textAlign: TextAlign.center,
                        style: heading.copyWith(
                          fontSize: long ? font * .9 : font,
                          height: 1.14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
