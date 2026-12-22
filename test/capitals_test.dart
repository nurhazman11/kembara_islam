import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/main.dart';
import 'package:kembara_islam/journey.dart';
import 'package:kembara_islam/city_challenges.dart';
import 'package:kembara_islam/atlas.dart';

import 'package:kembara_islam/nile_diagram.dart';

void main() {
  test('Jawapan corak enamel sepadan dengan motif tersembunyi', () {
    expect(lampBands.map((row) => row.last), cityChapters[6]![2].order);
  });
  test('Semua misi mempunyai jawapan dan kemajuan berasingan', () {
    expect(JourneyProgress.keys.values.toSet().length, 8);
    for (final city in cityStops.keys) {
      expect(profiles[city]!.length, 4);
      expect(cityStops[city]!.length, 5);
      for (final entry in cityChapters[city]!) {
        expect(entry.hints.length, entry.order.length);
        expect(entry.facts.length, entry.order.length);
        expect(entry.order.toSet().length, entry.order.length);
        for (final i in entry.order) {
          expect(i, inInclusiveRange(0, entry.options.length - 1));
        }
      }
    }
  });
  for (final id in cityStops.keys) {
    testWidgets('Tokoh dan perjalanan ${places[id].city}', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      final path = JourneyProgress(city: id);
      final damascus = JourneyProgress();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> press(String label) => tap(find.text(label).last);
      Future<void> key(String name) => tap(find.byKey(ValueKey(name)));
      await t.pumpWidget(KembaraApp(routes: {0: damascus, id: path}));
      await t.tap(find.byKey(const ValueKey('start-journey')));
      await t.pumpAndSettle();
      await key('map-$id');
      await press('Tokoh');
      for (final p in profiles[id]!) {
        expect(find.text(p.name), findsOneWidget);
        expect(find.text(p.field), findsOneWidget);
      }
      await press('Tutup');
      if (id == 7) return;
      for (int i = 1; i <= 5; i++) {
        await press(i == 1 ? 'Mula' : 'Ke CP $i');
        expect(path.complete(i), isFalse);
        final task = path.challenge!;
        if (task.arches) {
          for (final j in [0, 3, 4, 5, 6]) {
            await key('arch-$j');
          }
        } else if (task.algebra) {
          for (final n in [7, 5, 4]) {
            for (int j = 1; j < n; j++) {
              await tap(find.byTooltip('Tambah satu buku'));
            }
            await press('Sahkan kiraan');
          }
        } else {
          final entry = cityChapters[id]![i - 1];
          if (i == 4) {
            await press('Tokoh');
            await press('Tutup');
          }
          await key('answer-${(entry.order.first + 1) % entry.options.length}');
          expect(task.step, 0);
          for (final j in entry.order) {
            await key('answer-$j');
          }
        }
        expect(task.solved, isTrue);
        await press(i < 5 ? 'Selesai CP $i' : 'Ambil cop ${places[id].city}');
        expect(path.done, i);
      }
      expect(damascus.done, 0);
      expect(find.text('Cop ${places[id].city} · 5/5'), findsOneWidget);
      await press('Ulang misi');
      await key('stop-1');
      await tap(find.byTooltip('Kembali ke peta'));
      expect(path.done, 5);
    });
  }
}
