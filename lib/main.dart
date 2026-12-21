import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'chart.dart';
import 'book/umayyah.dart';
import 'explore.dart';
import 'journey.dart';
import 'scene.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final paths = await Future.wait(
    JourneyProgress.keys.keys.map(JourneyProgress.load),
  );
  runApp(KembaraApp(routes: {for (final route in paths) route.city: route}));
}

class KembaraApp extends StatelessWidget {
  const KembaraApp({super.key, this.routes = const {}});
  final Map<int, JourneyProgress> routes;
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
    home: AtlasPage(routes: routes),
  );
}

class AtlasPage extends StatefulWidget {
  const AtlasPage({super.key, this.routes = const {}});
  final Map<int, JourneyProgress> routes;
  @override
  State<AtlasPage> createState() => _AtlasPageState();
}

class _AtlasPageState extends State<AtlasPage> {
  final book = BookProgress();
  late final routes = {
    for (final city in JourneyProgress.keys.keys)
      city: widget.routes[city] ?? JourneyProgress(city: city),
  };
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, c) => _Voyage(
          key: ValueKey(c.biggest),
          book: book,
          routes: routes,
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
    required this.routes,
  });
  final Map<int, JourneyProgress> routes;
  final BookProgress book;
  final ChartLayout chart;
  @override
  State<_Voyage> createState() => _VoyageState();
}

class _VoyageState extends State<_Voyage> with SingleTickerProviderStateMixin {
  final camera = TransformationController();
  late final AnimationController flight = AnimationController(vsync: this);
  late Matrix4 from, to;
  bool entering = false, returning = false;
  bool overviewReady = false, overviewFailed = false;
  Timer? timeout;
  ValueChanged<String>? send;
  int hover = -1;

  void overviewStatus(bool ok) {
    if (!mounted || overviewFailed) return;
    timeout?.cancel();
    setState(() {
      overviewReady = ok;
      overviewFailed = !ok;
    });
    if (ok) syncOverview();
  }

  void syncOverview() {
    if (!overviewReady || (entering && !returning)) return;
    final matrix = camera.value;
    final points = <List<double>>[];
    for (var i = 0; i < places.length; i++) {
      final p = MatrixUtils.transformPoint(matrix, chart.point(i.toDouble()));
      points.add([p.dx, p.dy]);
    }
    final layout = jsonEncode({
      'w': chart.size.width,
      'h': chart.size.height,
      'd': chart.diameter * matrix.entry(0, 0),
      'points': points,
    });
    send?.call('layout:$layout');
  }

  void highlight(int i, bool active) {
    if (!overviewReady || entering || (!active && hover != i)) return;
    hover = active ? i : -1;
    send?.call('hover:$hover');
  }

  void flyTo(int index, {bool reverse = false}) {
    final view = chart.size;
    final header = view.height < 500 ? 50.0 : 76.0;
    final footer = view.height < 500 ? 54.0 : 94.0;
    final height =
        view.height -
        header -
        footer -
        (widget.routes.containsKey(index) ? 60 : 0);
    final aspect = view.width / math.max(height, 1);
    final worldWidth = index != 0 && widget.routes.containsKey(index)
        ? math.max(56.0, aspect * 35)
        : math.max(34.0, math.min(2.6, aspect) * 25);
    final approach = jsonEncode({
      'id': index,
      'center': header + height / 2,
      'scale': view.width / worldWidth * (reverse ? .84 : 1),
      'ms': reverse ? 900 : 850,
      'reverse': reverse,
      'delay': reverse ? 430 : 0,
    });
    send?.call('enter:$approach');
  }

  ChartLayout get chart => widget.chart;

  @override
  void initState() {
    super.initState();
    timeout = Timer(const Duration(seconds: 12), () => overviewStatus(false));
    camera.addListener(syncOverview);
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
    timeout?.cancel();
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
    if (index == 1 && !widget.routes[0]!.unlocked) {
      final start = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Baghdad masih terkunci'),
          content: Text(
            'Selesaikan empat hentian di Damsyik dan dapatkan sekurang-kurangnya $passingScore/5 dalam kuiz akhir.\n\n${widget.routes[0]!.done} daripada 4 hentian selesai.',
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
      // Build the destination concurrently, then reveal it at the end of
      // the approach. Both cameras finish with the same scale and angle.
      final animate = overviewReady && !MediaQuery.disableAnimationsOf(context);
      if (animate) flyTo(index);
      var city = index;
      final journey = PageRouteBuilder<void>(
        transitionDuration: animate
            ? const Duration(milliseconds: 1120)
            : Duration.zero,
        allowSnapshotting: false,
        reverseTransitionDuration: animate
            ? const Duration(milliseconds: 1400)
            : Duration.zero,
        // Keep the same route if Rafi goes straight from Damascus to Baghdad.
        pageBuilder: (_, _, _) => StatefulBuilder(
          builder: (_, changeCity) => ExplorePage(
            key: ValueKey(city),
            index: city,
            book: widget.book,
            routes: widget.routes,
            onBaghdad: () => changeCity(() => city = 1),
          ),
        ),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animate
              ? animation.drive(
                  CurveTween(
                    curve: animation.status == AnimationStatus.reverse
                        ? const Interval(.62, .79, curve: Curves.easeInOut)
                        : const Interval(.72, 1, curve: Curves.easeOut),
                  ),
                )
              : animation,
          child: child,
        ),
      );
      // push completes when the pop starts. Keep the model in flight until
      // the reverse transition has actually finished.
      await Navigator.of(context).push(journey);
      if (!mounted) return;
      setState(() => returning = true);
      camera.value = Matrix4.identity();
      if (animate && overviewReady) flyTo(city, reverse: true);
      await journey.completed;
    } finally {
      if (mounted) {
        setState(() {
          entering = false;
          returning = false;
          hover = -1;
        });
        send?.call('reset');
        syncOverview();
      }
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
        'Di bandar yang ada misi, tekan tanda ? untuk petunjuk. Dalam bandar 3D, seret untuk memutar dan tekan nama tempat untuk mendekat. Pilih “Peta asal” untuk melihat ilustrasi penuh.',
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
    final showModels = overviewReady;
    return AbsorbPointer(
      absorbing: entering,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<Matrix4>(
            valueListenable: camera,
            builder: (_, matrix, child) =>
                Transform(transform: matrix, child: child),
            child: AnimatedOpacity(
              opacity: entering && !returning ? 0 : 1,
              duration: Duration(milliseconds: returning ? 950 : 440),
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
                ],
              ),
            ),
          ),
          if (!overviewFailed)
            IgnorePointer(
              child: SceneView(
                index: -1,
                bind: (fn) => send = fn,
                onReady: overviewStatus,
                onEvent: (_) {},
              ),
            ),
          InteractiveViewer(
            key: const ValueKey('atlas-view'),
            transformationController: camera,
            minScale: 1,
            maxScale: 6,
            onInteractionStart: (_) => flight.stop(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                for (int i = 0; i < places.length; i++)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: chart.point(i.toDouble()),
                      width: d * 1.24,
                      height: d * 1.36,
                    ),
                    child: AnimatedOpacity(
                      opacity: entering ? 0 : 1,
                      duration: const Duration(milliseconds: 160),
                      child: _Port(
                        index: i,
                        locked: i == 1 && !widget.routes[0]!.unlocked,
                        diameter: d,
                        models: showModels,
                        onHighlight: (b) => highlight(i, b),
                        onTap: () => visit(i),
                      ),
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
                              'Tekan kerajaan untuk diteroka',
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
    required this.models,
    required this.onHighlight,
  });
  final int index;
  final bool locked, models;
  final ValueChanged<bool> onHighlight;
  final double diameter;
  final VoidCallback onTap;
  @override
  State<_Port> createState() => _PortState();
}

class _PortState extends State<_Port> {
  bool active = false;
  void highlight(bool value) {
    setState(() => active = value);
    widget.onHighlight(value);
  }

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
        onShowHoverHighlight: highlight,
        onShowFocusHighlight: highlight,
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
                if (widget.models)
                  Positioned(
                    top: d * .972,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: d * 1.21,
                        maxHeight: d * .38,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: d * .057,
                        vertical: d * .036,
                      ),
                      decoration: BoxDecoration(
                        color: active ? gold : const Color(0xff092f34),
                        borderRadius: BorderRadius.circular(d * .085),
                        border: Border.all(color: gold, width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 5,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.locked)
                              Icon(
                                Icons.lock_rounded,
                                color: active ? ink : gold,
                                size: font * .95,
                              )
                            else
                              Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: font * .88,
                                  color: active ? ink : gold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            SizedBox(width: d * .044),
                            Text(
                              long && d < 130 ? 'Umayyah\nAndalusia' : p.era,
                              textAlign: TextAlign.center,
                              style: heading.copyWith(
                                fontSize: font,
                                color: active ? ink : cream,
                                height: 1.18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else ...[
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
                        if (active)
                          const BoxShadow(color: gold, blurRadius: 15),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
