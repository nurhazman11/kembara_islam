import 'package:material_ui/material_ui.dart';

import 'atlas.dart';

/// Storyboard preview. The activities are not presented as playable controls.
class UmayyahMission extends StatelessWidget {
  const UmayyahMission({super.key});

  static const stages = [
    (
      icon: Icons.search_rounded,
      title: 'Cari tiga petunjuk',
      detail: 'Bantu Rafi mencari pokok, bangunan dan sungai pada panel mozek Masjid Agung. Imbas setiap corak untuk menyimpan lakarannya.',
    ),
    (
      icon: Icons.extension_outlined,
      title: 'Sambung mozek',
      detail: 'Pokok sudah di sebelah kiri. Seret dua lagi cebisan ke tempatnya. Ikut garisan biru supaya aliran sungai bersambung.',
    ),
    (
      icon: Icons.location_city_rounded,
      title: 'Teka ibu kota',
      detail: 'Pilih nama ibu kota Kerajaan Umayyah pada label pameran. Jawapan yang betul memberi Rafi cop Damsyik untuk pasportnya.',
    ),
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff0e3c40),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 570),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'BAB 1   •   PRATONTON MISI',
              style: TextStyle(color: gold, letterSpacing: 1.5, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text('Rahsia Mozek Emas', style: heading.copyWith(fontSize: 24)),
            const SizedBox(height: 10),
            const Text(
              'Terokai Damsyik dalam 3D. Tiga cabaran di bawah masih dalam perancangan.',
              style: TextStyle(color: mint, height: 1.5),
            ),
            for (final (i, stage) in stages.indexed) ...[
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0x426bb7ae)),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(stage.icon, color: gold, size: 26),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}. ${stage.title}',
                          style: heading.copyWith(color: gold, fontSize: 17),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stage.detail,
                          style: const TextStyle(color: cream, height: 1.48),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
