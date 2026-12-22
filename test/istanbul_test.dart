import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/journey.dart';
import 'package:kembara_islam/main.dart';

void main() {
  test('Istanbul memerlukan tugasan yang betul pada setiap hentian', () {
    final path = JourneyProgress(city: 7);
    expect(path.arrive(5), isFalse);
    expect(path.arrive(1), isTrue);
    expect(path.complete(1), isFalse);
    expect(path.challenge!.choose(0), isFalse);
    expect(path.challenge!.step, 0);
    for (final step in [1, 2, 3]) {
      expect(path.challenge!.choose(step), isTrue);
    }
    expect(path.complete(1), isTrue);
    expect(path.complete(1), isFalse);
    expect(JourneyProgress(done: 5, city: 7).unlocked, isTrue);
    expect(JourneyProgress(done: 5).unlocked, isTrue);
    expect(JourneyProgress(done: 6).done, 0);
    expect(JourneyProgress(done: 6, city: 7).done, 0);
  });

  testWidgets('Lima misi, sambung, ulang dan cop Istanbul pada skrin kecil', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.reset);
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> press(String s) => tap(find.text(s).last);
    Future<void> key(String s) => tap(find.byKey(ValueKey(s)));
    final path = JourneyProgress(city: 7), damascus = JourneyProgress();
    await t.pumpWidget(KembaraApp(routes: {0: damascus, 7: path}));
    await t.tap(find.byKey(const ValueKey('start-journey')));
    await t.pumpAndSettle();
    await key('map-7');
    await press('Mula');
    await press('Mehmed II');
    expect(path.challenge!.step, 0);
    await press('Osman I');
    await tap(find.byTooltip('Kembali ke peta'));
    await press('Buka CP 1');
    expect(path.challenge!.step, 1);
    await press('Anatolia');
    await press('1299');
    await press('Selesai CP 1');
    await press('Misi');
    await key('stop-2');
    for (final i in [2, 1, 0]) {
      await key('answer-$i');
    }
    await press('Selesai CP 2');
    await press('Ke CP 3');
    for (final i in [2, 0, 1]) {
      await key('answer-$i');
    }
    await press('Selesai CP 3');
    await press('Ke CP 4');
    expect(path.complete(4), isFalse);
    for (final i in [0, 1, 1, 2, 2, 2, 3]) {
      await key('iznik-$i');
    }
    await press('Selesai CP 4');
    await press('Ke CP 5');
    for (final i in [2, 3, 0, 1]) {
      await key('answer-$i');
    }
    await press('Ambil cop Istanbul');
    expect(path.unlocked, isTrue);
    expect(damascus.done, 0);
    expect(find.text('Cop Istanbul · 5/5'), findsOneWidget);
    await press('Ulang misi');
    await key('stop-1');
    await tap(find.byTooltip('Kembali ke peta'));
    expect(path.done, 5);
    await tap(find.byTooltip('Semua peta'));
    await key('map-1');
    expect(find.text('Baghdad · Abbasiyah'), findsOneWidget);
  });
}
