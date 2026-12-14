import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/book/rafi_book.dart';
import 'package:kembara_islam/book/umayyah.dart';

void main() {
  late BookProgress data;
  Future<void> open(
    WidgetTester t,
    Section tab, {
    Size size = const Size(390, 844),
  }) async {
    data = BookProgress();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: RafiBook(progress: data, initial: tab),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, String text) async {
    final target = find.text(text).last;
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  for (final size in const [Size(320, 568), Size(844, 390), Size(1280, 800)]) {
    testWidgets('Buku, selakan, mod dan sumber pada $size', (t) async {
      await open(t, Section.notes, size: size);
      await press(t, 'Terperinci');
      expect(data.detailed, isTrue);
      for (int i = 0; i < lessons.length; i++) {
        expect(find.text(lessons[i].title), findsOneWidget);
        expect(find.text(lessons[i].more), findsOneWidget);
        for (final id in lessons[i].refs) {
          expect(find.text(sources[id].title), findsOneWidget);
          expect(Uri.parse(sources[id].url).scheme, 'https');
        }
        if (i < lessons.length - 1) await press(t, 'Selak');
      }
      await press(t, 'Mula misi');
      expect(find.text('Rahsia Mozek Emas'), findsOneWidget);
      await press(t, 'Rujukan');
      for (final s in sources) {
        expect(find.text(s.title), findsOneWidget);
      }
    });
  }
  testWidgets('Cari motif, sambung mozek dan dapatkan cop', (t) async {
    await open(t, Section.mission);
    final art = find.byKey(const ValueKey('motifs'));
    final r = t.getRect(art);
    for (final pos in [.17, .52, .9]) {
      await t.tapAt(Offset(r.left + pos * r.width, r.top + .42 * r.height));
      await t.pumpAndSettle();
    }
    expect(data.found.length, 3);
    await press(t, 'Sambung mozek');
    for (int i = 1; i < 3; i++) {
      await t.tap(find.byKey(ValueKey('tile-$i')));
      await t.pumpAndSettle();
    }
    expect(data.tiles, [0, 1, 2]);
    await press(t, 'Teka ibu kota');
    await press(t, 'Baghdad');
    expect(data.stamped, isFalse);
    await press(t, 'Damsyik');
    expect(data.stamped, isTrue);
    await press(t, 'Teruskan ke kuiz');
    expect(find.text(questions.first.text), findsOneWidget);
  });
  testWidgets('Kuiz, rujuk nota, skor dan ulang', (t) async {
    await open(t, Section.quiz);
    for (final (i, q) in questions.indexed) {
      await press(t, q.choices[i == 0 ? 0 : q.answer]);
      expect(find.text(q.reason), findsOneWidget);
      if (i == 0) {
        await press(t, 'Semak nota');
        expect(find.text(lessons.first.title), findsOneWidget);
        await press(t, 'Kuiz');
      }
      await press(
        t,
        i + 1 == questions.length ? 'Lihat skor' : 'Soalan seterusnya',
      );
    }
    expect(find.text('Skor 4 / 5'), findsOneWidget);
    await press(t, 'Cuba lagi');
    expect(data.answers, isEmpty);
    expect(data.question, 0);
  });
  testWidgets(
    'Audio Bahasa Melayu membaca mod aktif dan berhenti apabila diselak',
    (t) async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('flutter_tts');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'isLanguageAvailable' ? true : 1;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await open(t, Section.notes);
      await press(t, 'Terperinci');
      await press(t, 'Dengar');
      expect(
        calls.firstWhere((e) => e.method == 'setLanguage').arguments,
        'ms-MY',
      );
      expect(
        calls.firstWhere((e) => e.method == 'speak').arguments,
        contains(lessons.first.more),
      );
      await press(t, 'Selak');
      expect(calls.last.method, 'stop');
      expect(find.text('Dengar'), findsOneWidget);
    },
  );
}
