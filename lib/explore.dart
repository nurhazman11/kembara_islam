import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'scene.dart';
import 'umayyah_mission.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.index});
  final int index;
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final picture = TransformationController();
  bool mission = false,
      failed = false,
      ready = false,
      original = false,
      pins = true;
  Timer? timer;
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
    });
  }

  @override
  void dispose() {
    timer?.cancel();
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

  @override
  Widget build(BuildContext context) {
    final p = places[widget.index];
    return PopScope(
      canPop: !mission,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && mission) setState(() => mission = false);
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final small = c.maxHeight < 500;
              final header = small ? 50.0 : 76.0;
              final footer = small ? 54.0 : 94.0;
              final view = Size(c.maxWidth, c.maxHeight - header - footer);
              Widget control(String cmd, IconData icon, String label) =>
                  IconButton(
                    tooltip: label,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () => command(cmd, view),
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
                          tooltip: mission ? 'Tutup misi' : 'Semua peta',
                          onPressed: () {
                            if (mission) {
                              setState(() => mission = false);
                            } else {
                              Navigator.pop(context);
                            }
                          },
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
                        if (widget.index == 0 && !mission)
                          TextButton(
                            onPressed: () => setState(() => mission = true),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                            ),
                            child: const Text('Misi'),
                          ),
                        if (ready && !mission)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              onPressed: () {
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
                            offstage: original || mission,
                            child: SceneView(
                              index: widget.index,
                              onReady: onReady,
                              bind: (fn) => send = fn,
                            ),
                          ),
                        if (original && !mission)
                          InteractiveViewer(
                            transformationController: picture,
                            maxScale: 6,
                            child: MapArt(widget.index),
                          ),
                        if (failed && !original && !mission)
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
                        if (mission) const UmayyahMission(),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: footer,
                    child: Center(
                      child: mission
                          ? FilledButton.icon(
                              onPressed: () => setState(() => mission = false),
                              icon: const Icon(Icons.arrow_back_rounded),
                              label: const Text('Kembali ke peta'),
                            )
                          : failed && !original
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
                                      control(
                                        'out',
                                        Icons.remove,
                                        'Zum keluar',
                                      ),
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
      ),
    );
  }
}
