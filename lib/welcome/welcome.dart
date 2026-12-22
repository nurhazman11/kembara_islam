import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../atlas.dart';
import 'backdrop.dart';
import 'lips.dart';
import 'rafi.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, required this.atlas});
  final WidgetBuilder atlas;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  final position = ValueNotifier<int>(0);
  AudioPlayer? player;
  StreamSubscription<Duration>? clock;
  StreamSubscription<void>? end;
  bool speaking = false, away = false, failed = false;
  String phrase = greetingAt(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Browsers need a user gesture to unlock audible media.
    if (!kIsWeb && Platform.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !away && !speaking) talk();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.stop();
    } else if (!motion.isAnimating) {
      motion.repeat();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && speaking) silence();
  }

  void onPosition(Duration value) {
    if (!mounted || !speaking) return;
    final ms = value.inMilliseconds;
    position.value = ms;
    final next = greetingAt(ms);
    if (next != phrase) setState(() => phrase = next);
  }

  void finish({bool error = false}) {
    if (!mounted || !speaking) return;
    position.value = 0;
    setState(() {
      speaking = false;
      failed = error;
      phrase = greetingAt(0);
    });
  }

  Future<void> talk() async {
    if (away) return;
    if (speaking) {
      await silence();
      return;
    }
    setState(() {
      speaking = true;
      failed = false;
    });
    try {
      final voice = player ??= AudioPlayer();
      clock ??= voice.onPositionChanged.listen(onPosition);
      end ??= voice.onPlayerComplete.listen(
        (_) => finish(),
        onError: (_) => finish(error: true),
      );
      await voice.play(AssetSource('audio/rafi.mp3'));
    } catch (_) {
      finish(error: true);
    }
  }

  Future<void> silence() async {
    finish();
    try {
      await player?.stop();
    } catch (_) {
      // A disconnected audio device must never block access to the game.
    }
  }

  Future<void> start() async {
    if (away) return;
    away = true;
    unawaited(silence());
    final reduce = MediaQuery.disableAnimationsOf(context);
    final duration = Duration(milliseconds: reduce ? 0 : 410);
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (context, _, _) => widget.atlas(context),
        transitionsBuilder: (_, animation, _, child) {
          final fade = animation.drive(CurveTween(curve: Curves.easeOutCubic));
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: Tween(begin: .94, end: 1.0).animate(fade),
              child: child,
            ),
          );
        },
      ),
    );
    if (mounted) away = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    clock?.cancel();
    end?.cancel();
    player?.dispose();
    motion.dispose();
    position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final voiceLabel = speaking ? 'Hentikan suara Rafi' : 'Dengar suara Rafi';
    return Scaffold(
      body: PalaceTerrace(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final compact = c.maxHeight < 520;
              final gap = compact ? 3.0 : 13.0;
              final titleHeight = math.min(
                116.0,
                math.min(c.maxWidth * .18, c.maxHeight * .151),
              );
              final titleGap = compact ? 5.0 : 14.0;
              final buttonHeight = compact ? 50.0 : 62.0;
              final remaining =
                  c.maxHeight -
                  titleHeight -
                  titleGap -
                  buttonHeight -
                  gap -
                  (compact ? 20 : 55);
              final avatarHeight = math.max(
                1.0,
                math.min(548.0, math.min(c.maxWidth * .98, remaining * .88)),
              );
              final avatarWidth = avatarHeight * 400 / 480;
              final bubbleHeight = math.min(
                58.0,
                math.max(32.0, remaining - avatarHeight),
              );
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: titleHeight,
                        width: c.maxWidth * .88,
                        child: const AdventureTitle(),
                      ),
                      SizedBox(height: titleGap),
                      Semantics(
                        button: true,
                        label: voiceLabel,
                        value: phrase,
                        child: Tooltip(
                          message: voiceLabel,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            key: const ValueKey('rafi-voice'),
                            onTap: talk,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: bubbleHeight,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(28),
                                        color: cream,
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x33001e23),
                                            offset: Offset(0, 5),
                                            blurRadius: 12,
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              speaking
                                                  ? Icons.stop_circle_rounded
                                                  : Icons.volume_up_rounded,
                                              size: 25,
                                              color: const Color(0xff08776e),
                                            ),
                                            const SizedBox(width: 9),
                                            Text(
                                              failed
                                                  ? 'Cuba suara semula'
                                                  : phrase,
                                              style: const TextStyle(
                                                color: ink,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                RepaintBoundary(
                                  child: CustomPaint(
                                    size: Size(avatarWidth, avatarHeight),
                                    painter: const _Stars(),
                                    foregroundPainter: RafiPainter(
                                      motion,
                                      position,
                                      reduced,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: gap),
                      Container(
                        width: math.min(c.maxWidth - 40, 306),
                        height: buttonHeight,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xffffde89), Color(0xffffb844)],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xffffe4a2),
                            width: 1.6,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66021c23),
                              offset: Offset(0, 12),
                              blurRadius: 17,
                            ),
                            BoxShadow(
                              color: Color(0xffb96722),
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextButton(
                          key: const ValueKey('start-journey'),
                          onPressed: start,
                          style: TextButton.styleFrom(
                            foregroundColor: ink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Mula mengembara',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(width: 14),
                                Icon(Icons.arrow_forward_rounded, size: 25),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Stars extends CustomPainter {
  const _Stars();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 400);
    final paint = Paint()..color = gold;
    for (final (x, y, r) in [
      (45.0, 186.0, 13.0),
      (64.0, 160.0, 4.0),
      (328.0, 47.0, 10.0),
      (339.0, 340.0, 9.0),
      (58.0, 363.0, 6.0),
    ]) {
      final path = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x, y, x + r * .74, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r * .74, y)
        ..quadraticBezierTo(x, y, x, y - r);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Stars old) => false;
}
