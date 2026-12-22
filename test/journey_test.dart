import 'package:flutter_test/flutter_test.dart';
import 'package:kembara_islam/book/umayyah.dart';
import 'package:kembara_islam/journey.dart';
import 'package:kembara_islam/city_challenges.dart';
import 'package:kembara_islam/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Cop Damsyik lama kekal dan CP 4 baharu masih memerlukan kuiz', () {
    expect(
      [for (int i = 0; i <= 4; i++) JourneyProgress.migrateDamascus(i)],
      [0, 1, 2, 3, 5],
    );
    expect(JourneyProgress(done: 4).unlocked, isFalse);
    expect(
      JourneyProgress(done: JourneyProgress.migrateDamascus(4)).unlocked,
      isTrue,
    );
    expect(JourneyProgress.keys[0], 'umayyah.route.v2');
  });
  test('Tiada pintasan atau tuntutan berganda', () {
    final path = JourneyProgress(done: 99);
    expect(path.done, 0);
    expect(path.arrive(2), isFalse);
    expect(path.complete(1), isFalse);
    expect(path.arrive(1), isTrue);
    expect(path.complete(1), isFalse);
    path.tasks.tiles.setAll(0, [0, 1, 2]);
    expect(path.complete(1), isTrue);
    expect(path.complete(1), isFalse);
    expect(path.arrive(4), isFalse);
    expect(path.position, 1);
    expect(path.unlocked, isFalse);
  });

  testWidgets('Dari Damsyik ke Baghdad dengan semua tugasan', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> press(String label) => tap(find.text(label).last);
    final path = JourneyProgress();
    await t.pumpWidget(KembaraApp(routes: {0: path}));
    await t.tap(find.byKey(const ValueKey('start-journey')));
    await t.pumpAndSettle();
    await tap(find.byKey(const ValueKey('map-0')));
    await press('Mula');
    expect(find.text('Kuiz'), findsNothing);
    await tap(find.byTooltip('Kembali ke peta'));
    expect(path.done, 0);
    await press('Buka CP 1');
    await tap(find.byKey(const ValueKey('tile-1')));
    await tap(find.byKey(const ValueKey('tile-2')));
    await press('Selesai CP 1');
    expect(path.done, 1);
    await press('Misi');
    await tap(find.byKey(const ValueKey('stop-1')));
    expect(find.byKey(const ValueKey('tile-1')), findsOneWidget);
    await tap(find.byTooltip('Kembali ke peta'));
    expect(path.done, 1);
    await press('Ke CP 2');
    expect(find.text(lessons.first.title), findsOneWidget);
    await press('Jawab');
    await press('Baghdad');
    expect(path.done, 1);
    await press('Damsyik');
    expect(path.done, 2);
    await press('Ke CP 3');
    final art = t.getRect(find.byKey(const ValueKey('motifs')));
    for (final x in [.17, .52, .9]) {
      await t.tapAt(
        Offset(art.left + x * art.width, art.top + .42 * art.height),
      );
      await t.pumpAndSettle();
    }
    await press('Selesai CP 3');
    expect(path.done, 3);
    await press('Ke CP 4');
    await press('Tokoh');
    for (final p in profiles[0]!) {
      expect(find.text(p.name), findsWidgets);
      expect(find.text(p.field), findsOneWidget);
    }
    await press('Tutup');
    await tap(find.byKey(const ValueKey('answer-0')));
    expect(path.challenge!.step, 0);
    for (final choice in damascusPeople.order) {
      await tap(find.byKey(ValueKey('answer-$choice')));
    }
    await press('Selesai CP 4');
    expect(path.done, 4);
    expect(path.unlocked, isFalse);
    await press('Ke CP 5');
    for (final score in [2, 3]) {
      for (final (i, q) in questions.indexed) {
        await press(
          q.choices[i < score ? q.answer : (q.answer + 1) % q.choices.length],
        );
        await press(i == 4 ? 'Lihat skor' : 'Soalan seterusnya');
      }
      expect(find.text('Skor $score / 5'), findsOneWidget);
      if (score < 3) {
        expect(path.unlocked, isFalse);
        expect(find.text('Ambil cop Damsyik'), findsNothing);
        await press('Cuba lagi');
      }
    }
    await press('Ambil cop Damsyik');
    expect(path.unlocked, isTrue);
    await press('Ke Baghdad');
    expect(find.text('Baghdad · Abbasiyah'), findsOneWidget);
    await tap(find.byTooltip('Semua peta'));
    await tap(find.byKey(const ValueKey('map-1')));
    expect(find.text('Baghdad · Abbasiyah'), findsOneWidget);
  });
}
