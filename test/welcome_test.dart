import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/main.dart';
import 'package:kembara_islam/scene.dart';
import 'package:kembara_islam/welcome/lips.dart';
import 'package:kembara_islam/welcome/rafi.dart';

void main() {
  testWidgets('Bibir ikut kedudukan rakaman termasuk jeda dan ulangan', (
    t,
  ) async {
    expect(
      (await rootBundle.load('assets/audio/rafi.mp3')).lengthInBytes,
      greaterThan(40000),
    );
    for (final ms in [0, 546, 1300, 1800, 3000, 4048, 5700, 6220, 6800, 7300]) {
      expect(lipsAt(ms).gap, 0, reason: 'Jeda atau m pada ${ms}ms');
    }
    expect(lipsAt(957).round, 1);
    expect(lipsAt(2494).gap, greaterThan(lipsAt(2605).gap));
    expect(lipsAt(2681).width, greaterThan(lipsAt(3941).width));
    expect(greetingAt(2400), 'Saya Rafi.');
    expect(greetingAt(0), 'Assalamualaikum!');
    expect(lipsAt(213).gap, greaterThan(0));
  });
  for (final size in const [Size(320, 568), Size(844, 390), Size(1366, 768)]) {
    testWidgets('Rafi membuka atlas dan menyambut semula pada $size', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KembaraApp());
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byType(SceneView), findsNothing);
      final title = find.bySemanticsLabel('Jejak Khalifah');
      expect(title, findsOneWidget);
      expect(
        t.getBottomLeft(title).dy,
        lessThanOrEqualTo(
          t.getTopLeft(find.byKey(const ValueKey('rafi-voice'))).dy,
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.foregroundPainter is RafiPainter,
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('rafi-voice')).hitTestable(),
        findsOneWidget,
      );
      final button = find.text('Mula mengembara');
      expect(button.hitTestable(), findsOneWidget);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('map-7')).hitTestable(), findsOneWidget);
      await t.tap(find.byTooltip('Kembali ke Rafi'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      await t.pump();
      expect(button.hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
