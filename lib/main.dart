import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'atlas.dart';
import 'explore.dart';

void main() => runApp(const KembaraApp());

class KembaraApp extends StatelessWidget {
  const KembaraApp({super.key});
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
    home: const AtlasPage(),
  );
}

class AtlasPage extends StatelessWidget {
  const AtlasPage({super.key});
  void help(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Cara meneroka', style: heading),
      scrollable: true,
      content: const Text(
        'Pilih satu peta untuk membuka bandar 3D. Tekan nama tempat untuk melihatnya dari dekat.\n\n'
        'Seret dengan satu jari atau tetikus untuk memutar. Cubit dengan dua jari atau gunakan roda tetikus untuk zum.\n\n'
        'Alihkan pandangan dengan dua jari atau seret sambil menekan butang kanan tetikus. Tekan ikon sasaran untuk kembali ke tengah.\n\n'
        'Pilih “Peta asal” untuk melihat ilustrasi. Tekan anak panah kembali untuk memilih kerajaan lain.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Faham'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -.55),
          radius: 1.18,
          colors: [Color(0xff1a5757), ink, Color(0xff051f28)],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth > c.maxHeight * 1.06;
            final compact = c.maxHeight < 510;
            final columns = wide ? 4 : 2, rows = 8 ~/ columns;
            final gap = math.min(c.maxWidth, c.maxHeight) < 500 ? 9.0 : 16.0;
            final header = compact
                ? 50.0
                : c.maxHeight < 720
                ? 76.0
                : 104.0;
            final h = (c.maxHeight - header - gap * rows) / rows;
            final w = (c.maxWidth - gap * (columns + 1)) / columns;
            final caption = math.min(h * .23, w > 240 ? 43.0 : 31.0);
            final width = math.min(410.0, math.min(w, (h - caption) * 1.5));
            final height = width / 1.5 + caption;
            final area = columns * width + (columns - 1) * gap;
            return Center(
              child: SizedBox(
                width: area,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: header,
                      child: Row(
                        children: [
                          Icon(
                            Icons.explore_rounded,
                            size: compact ? 30 : 46,
                            color: gold,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jejak Khalifah',
                                    style: heading.copyWith(
                                      fontSize: compact
                                          ? 20
                                          : w > 240
                                          ? 35
                                          : 27,
                                    ),
                                  ),
                                  if (!compact)
                                    Text(
                                      'Pilih peta untuk meneroka bandar 3D',
                                      style: TextStyle(
                                        color: mint,
                                        fontSize: w > 240 ? 16 : 13,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cara meneroka',
                            icon: const Icon(Icons.help_outline_rounded),
                            onPressed: () => help(context),
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (int i = 0; i < places.length; i++)
                          SizedBox(
                            width: width,
                            height: height,
                            child: _MapCard(index: i, caption: caption),
                          ),
                      ],
                    ),
                    SizedBox(height: gap),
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

class _MapCard extends StatelessWidget {
  const _MapCard({required this.index, required this.caption});
  final int index;
  final double caption;
  @override
  Widget build(BuildContext context) {
    final p = places[index];
    return Semantics(
      button: true,
      label: '${index + 1}. ${p.era}, ${p.city}. Teroka dalam 3D',
      child: Material(
        color: const Color(0xff12474c),
        elevation: 5,
        shadowColor: Colors.black54,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: const BorderSide(color: Color(0xb9efc479)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: MapArt(index, thumbnail: true)),
                SizedBox(
                  height: caption,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              p.era,
                              style: heading.copyWith(fontSize: caption * .49),
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: caption * .58,
                          color: gold,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: ValueKey('map-$index'),
                hoverColor: const Color(0x28ffda82),
                onTap: () => Navigator.of(context).push(
                  PageRouteBuilder<void>(
                    transitionDuration: const Duration(milliseconds: 420),
                    reverseTransitionDuration: const Duration(
                      milliseconds: 300,
                    ),
                    pageBuilder: (_, _, _) => ExplorePage(index: index),
                    transitionsBuilder: (_, animation, _, child) =>
                        FadeTransition(opacity: animation, child: child),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
