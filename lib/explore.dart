import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'journey.dart';
import 'city_challenges.dart';
import 'city_mission.dart';
import 'scene.dart';
import 'book/rafi_book.dart';
import 'book/umayyah.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.index,
    required this.book,
    required this.routes,
    required this.onBaghdad,
  });
  final VoidCallback onBaghdad;
  final Map<int, JourneyProgress> routes;
  final BookProgress book;
  final int index;
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final picture = TransformationController();
  bool reading = false,
      failed = false,
      ready = false,
      original = false,
      pins = true;
  Timer? timer, watchdog;
  // Playback position can move backwards without changing saved answers.
  late int location = hasRoute ? route.position : 0;
  int? destination;
  bool get walking => destination != null;
  String? message;
  bool get hasRoute => widget.routes.containsKey(widget.index);
  bool get hasProfiles => profiles.containsKey(widget.index);
  JourneyProgress get route => widget.routes[widget.index]!;
  String get cityName => places[widget.index].city;
  ValueChanged<String>? send;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 15), () => onReady(false));
  }

  void onReady(bool ok) {
    if (!mounted || failed) return;
    timer?.cancel();
    setState(() {
      ready = ok;
      failed = !ok;
      if (!ok) {
        destination = null;
        watchdog?.cancel();
        if (hasRoute) original = true;
      }
    });
    if (ok && hasRoute && location > 0) syncMap();
  }

  @override
  void dispose() {
    timer?.cancel();
    watchdog?.cancel();
    picture.dispose();
    super.dispose();
  }

  void command(String cmd, Size size) {
    if (!original) {
      if (cmd == 'pins') setState(() => pins = !pins);
      send?.call(cmd);
      return;
    }
    if (cmd == 'home') {
      picture.value = Matrix4.identity();
      return;
    }
    final old = picture.value.getMaxScaleOnAxis();
    final scale = (old * (cmd == 'in' ? 1.4 : 1 / 1.4)).clamp(1.0, 6.0);
    final focus = picture.toScene(size.center(Offset.zero));
    final dx = (size.width / 2 - focus.dx * scale).clamp(
      size.width * (1 - scale),
      0.0,
    );
    final dy = (size.height / 2 - focus.dy * scale).clamp(
      size.height * (1 - scale),
      0.0,
    );
    picture.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void syncMap() {
    if (!ready || !hasRoute) return;
    send?.call('sync:${route.done}:$location');
    send?.call('home');
  }

  void onEvent(String event) {
    if (!mounted || !ready || !hasRoute || reading) return;
    final match = RegExp(r'^(pin|arrive):([0-9])$').firstMatch(event);
    if (match == null) return;
    final cp = int.parse(match[2]!);
    if (cp > route.sites.length) return;
    if (match[1] == 'arrive') {
      if (cp == destination) reach(cp);
      return;
    }
    if (walking) return;
    if (cp == route.next || (cp == 0 && route.done == 0)) {
      advance();
    } else if (cp > 0 && cp <= route.done) {
      walkTo(cp);
    } else {
      setState(
        () => message = cp == 0
            ? (widget.index == 7 ? 'Jeti Istanbul' : 'Pintu masuk $cityName')
            : 'Selesaikan CP ${route.next} dahulu',
      );
      send?.call('place$cp');
    }
  }

  Future<void> missions() async {
    if (reading || walking) return;
    setState(() => reading = true);
    final cp = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text('Laluan $cityName'),
        content: SizedBox(
          width: 390,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, stop) in route.sites.indexed)
                ListTile(
                  key: ValueKey('stop-${i + 1}'),
                  contentPadding: EdgeInsets.zero,
                  enabled: i <= route.done,
                  title: Text('CP ${i + 1} · ${stop.site}'),
                  subtitle: Text(
                    i < route.done
                        ? 'Main semula · ${stop.activity}'
                        : stop.activity,
                  ),
                  trailing: Icon(
                    i < route.done
                        ? Icons.replay
                        : i == route.done
                        ? Icons.play_circle_fill
                        : Icons.lock_outline,
                  ),
                  onTap: () => Navigator.pop(context, i + 1),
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
    if (!mounted) return;
    setState(() => reading = false);
    if (cp == null) return;
    walkTo(cp);
  }

  void advance() {
    if (reading || walking || (!ready && !failed)) return;
    if (route.unlocked) {
      if (hasProfiles) {
        missions();
        return;
      }
      widget.onBaghdad();
      return;
    }
    walkTo(route.next);
  }

  void walkTo(int cp) {
    if (reading ||
        walking ||
        cp < 1 ||
        cp > route.sites.length ||
        cp > route.next) {
      return;
    }
    setState(() {
      message = null;
      if (ready) original = false;
    });
    if (failed) {
      reach(cp);
    } else {
      setState(() => destination = cp);
      send?.call('walk:$cp');
      // If rendering stops mid-walk, never grant the checkpoint automatically.
      watchdog = Timer(const Duration(seconds: 12), () {
        if (!mounted || !walking) return;
        setState(() {
          destination = null;
          message = 'Perjalanan terhenti. Cuba lagi.';
        });
        syncMap();
      });
    }
  }

  void reach(int cp) {
    if (cp > route.done && !route.arrived && !route.arrive(cp)) return;
    location = cp;
    watchdog?.cancel();
    setState(() => destination = null);
    openTask(cp);
  }

  Future<void> openCityTask(int cp) async {
    if (reading || walking) return;
    final replay = cp <= route.done;
    final challenge = replay
        ? CityChallenge(widget.index, cp)
        : route.challenge!;
    setState(() => reading = true);
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CityMission(challenge: challenge, replay: replay),
      ),
    );
    if (!mounted) return;
    final completed = accepted == true && !replay && route.complete(cp);
    setState(() {
      reading = false;
      message = completed && !route.unlocked ? 'CP $cp selesai' : null;
    });
    syncMap();
    if (completed && !await route.save() && mounted) {
      setState(() => message = 'Kemajuan disimpan untuk sesi ini sahaja');
    }
  }

  void openTask(int cp) {
    if (hasProfiles) {
      openCityTask(cp);
      return;
    }
    final tasks = cp <= route.done ? BookProgress() : route.tasks;
    final section = switch (cp) {
      2 => Section.notes,
      4 => Section.quiz,
      _ => Section.mission,
    };
    if (cp < 4) tasks.stage = const [1, 2, 0][cp - 1];
    openBook(section, cp: cp, tasks: tasks);
  }

  Future<void> openBook(Section section, {int? cp, BookProgress? tasks}) async {
    if (reading || walking) return;
    setState(() => reading = true);
    final result = await Navigator.of(context).push(
      MaterialPageRoute<BookResult>(
        builder: (_) => RafiBook(
          progress: tasks ?? widget.book,
          replay: cp != null && cp <= route.done,
          initial: section,
          checkpoint: cp,
          fromMap: true,
        ),
      ),
    );
    if (!mounted) return;
    final completed =
        result == BookResult.completed && cp != null && route.complete(cp);
    setState(() {
      reading = false;
      if (completed) message = route.unlocked ? null : 'CP $cp selesai';
    });
    if (cp != null) syncMap();
    if (result == BookResult.travel) advance();
    if (completed && !await route.save() && mounted) {
      setState(() => message = 'Kemajuan disimpan untuk sesi ini sahaja');
    }
  }

  Widget routeBar() {
    final complete = route.unlocked;
    final next = destination ?? route.next;
    final site = complete && !walking ? null : route.sites[next - 1];
    final action = walking
        ? 'Berjalan…'
        : complete
        ? (hasProfiles ? 'Ulang misi' : 'Ke Baghdad')
        : route.arrived
        ? 'Buka CP $next'
        : next == 1
        ? 'Mula'
        : 'Ke CP $next';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      height: 60,
      color: const Color(0xff12464a),
      child: Row(
        children: [
          Icon(complete ? Icons.verified : Icons.explore_outlined, color: gold),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    complete && !walking
                        ? (hasProfiles
                              ? 'Cop $cityName · 5/5'
                              : 'Cop Damsyik · 4/4')
                        : 'CP $next/${route.sites.length} · ${site!.site}',
                    style: heading.copyWith(fontSize: 18, color: gold),
                  ),
                  Text(
                    walking
                        ? 'Rafi menuju ke CP $next'
                        : message ??
                              (complete
                                  ? 'Semua misi selesai!'
                                  : site!.activity),
                    style: const TextStyle(fontSize: 14, color: cream),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: walking ? null : advance,
            style: FilledButton.styleFrom(
              minimumSize: const Size(88, 46),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) return;
      timer?.cancel();
      destination = null;
      watchdog?.cancel();
      if (ready && !original) send?.call('depart');
    },
    child: cityView(context),
  );

  Widget cityView(BuildContext context) {
    final p = places[widget.index];
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final small = c.maxHeight < 500;
            final header = small ? 50.0 : 76.0;
            final footer = small ? 54.0 : 94.0;
            final showRoute = hasRoute && (ready || failed);
            final view = Size(
              c.maxWidth,
              c.maxHeight - header - footer - (showRoute ? 60 : 0),
            );
            Widget control(String cmd, IconData icon, String label) =>
                IconButton(
                  tooltip: label,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: walking ? null : () => command(cmd, view),
                  icon: Icon(icon),
                  color: cmd == 'home' ? ink : gold,
                  style: cmd == 'home'
                      ? IconButton.styleFrom(backgroundColor: gold)
                      : null,
                );
            final hint = failed
                ? '3D tidak tersedia. Zum atau seret peta asal.'
                : original
                ? 'Zum dengan dua jari atau roda tetikus'
                : pins && hasRoute
                ? walking
                      ? 'Tugasan akan dibuka apabila Rafi tiba'
                      : 'Tekan ? untuk petunjuk  •  Seret untuk putar'
                : pins
                ? 'Seret untuk putar  •  Tekan nama tempat untuk zum'
                : 'Seret untuk putar  •  Cubit untuk zum';
            return Column(
              children: [
                SizedBox(
                  height: header,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Semua peta',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: FittedBox(
                          alignment: Alignment.centerLeft,
                          fit: BoxFit.scaleDown,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.city} · ${p.era}',
                                style: heading.copyWith(
                                  fontSize: small ? 19 : 24,
                                ),
                              ),
                              Text(
                                p.years,
                                style: const TextStyle(
                                  color: mint,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (hasRoute) ...[
                        const SizedBox(width: 10),
                        if (hasProfiles)
                          TextButton(
                            onPressed: walking
                                ? null
                                : () async {
                                    setState(() => reading = true);
                                    await showProfiles(context, widget.index);
                                    if (mounted) {
                                      setState(() => reading = false);
                                    }
                                  },
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: EdgeInsets.zero,
                              foregroundColor: gold,
                            ),
                            child: const Text('Tokoh'),
                          )
                        else
                          TextButton(
                            onPressed: walking
                                ? null
                                : () => openBook(Section.notes),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xff195154),
                              foregroundColor: gold,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(48, 48),
                            ),
                            child: const Text('Nota'),
                          ),
                        TextButton(
                          onPressed: walking || (!ready && !failed)
                              ? null
                              : missions,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(48, 48),
                          ),
                          child: const Text('Misi'),
                        ),
                      ],
                      if (ready && hasRoute && c.maxWidth < 470)
                        IconButton(
                          tooltip: original ? 'Lihat 3D' : 'Peta asal',
                          onPressed: walking
                              ? null
                              : () => setState(() => original = !original),
                          icon: Icon(
                            original ? Icons.view_in_ar : Icons.map_outlined,
                          ),
                        )
                      else if (ready)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            onPressed: walking
                                ? null
                                : () {
                                    setState(() => original = !original);
                                  },
                            child: Text(original ? 'Lihat 3D' : 'Peta asal'),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (!failed)
                        Offstage(
                          offstage: original || reading,
                          child: SceneView(
                            index: widget.index,
                            onReady: onReady,
                            onEvent: onEvent,
                            bind: (fn) => send = fn,
                          ),
                        ),
                      if (original)
                        InteractiveViewer(
                          transformationController: picture,
                          maxScale: 6,
                          child: MapArt(widget.index),
                        ),
                      if (failed && !original)
                        Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Bandar 3D tidak dapat dibuka.'),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: () =>
                                      setState(() => original = true),
                                  icon: const Icon(Icons.map_outlined),
                                  label: const Text('Peta asal'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (showRoute) routeBar(),
                SizedBox(
                  height: footer,
                  child: Center(
                    child: failed && !original
                        ? TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Kembali ke atlas'),
                          )
                        : !ready && !failed
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 14),
                              Text('Membuka bandar 3D…'),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!small)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    7,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      hint,
                                      style: const TextStyle(
                                        color: mint,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    control('out', Icons.remove, 'Zum keluar'),
                                    control('in', Icons.add, 'Zum masuk'),
                                    const SizedBox(width: 8),
                                    control(
                                      'home',
                                      Icons.center_focus_strong,
                                      'Pandangan asal',
                                    ),
                                    if (!original) ...[
                                      const SizedBox(width: 8),
                                      control(
                                        'left',
                                        Icons.rotate_left,
                                        'Putar kiri',
                                      ),
                                      control(
                                        'right',
                                        Icons.rotate_right,
                                        'Putar kanan',
                                      ),
                                      control(
                                        'pins',
                                        pins
                                            ? Icons.location_on_outlined
                                            : Icons.location_off_outlined,
                                        pins
                                            ? 'Sembunyikan nama tempat'
                                            : 'Tunjukkan nama tempat',
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
