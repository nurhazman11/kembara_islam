import 'package:material_ui/material_ui.dart';

const ink = Color(0xff082f36);
const gold = Color(0xffffd483);
const cream = Color(0xfffff6de);
const mint = Color(0xffc2e4dd);
const heading = TextStyle(
  fontFamily: 'AtlasSerif',
  fontWeight: FontWeight.w700,
  color: cream,
);
const places = [
  (city: 'Damsyik', era: 'Umayyah', years: '661–750 M'),
  (city: 'Baghdad', era: 'Abbasiyah', years: '750–1258 M'),
  (city: 'Córdoba', era: 'Umayyah Andalusia', years: '756–1031 M'),
  (city: 'Kaherah', era: 'Fatimiyah', years: '909–1171 M'),
  (city: 'Isfahan', era: 'Seljuk Agung', years: 'Sekitar 1040–1157 M'),
  (city: 'Kaherah', era: 'Ayyubiyah', years: '1171–1250 M di Mesir'),
  (city: 'Kaherah', era: 'Mamluk', years: '1250–1517 M'),
  (city: 'Istanbul', era: 'Uthmaniyah', years: 'Sekitar 1299–1922 M'),
];

class MapArt extends StatelessWidget {
  const MapArt(this.index, {super.key, this.thumbnail = false});
  final bool thumbnail;
  final int index;
  @override
  Widget build(BuildContext context) => Hero(
    tag: 'atlas-$index',
    child: Image.asset(
      'assets/maps/${index + 1}.webp',
      fit: BoxFit.contain,
      cacheWidth: thumbnail ? 540 : null,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
    ),
  );
}
