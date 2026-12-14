import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/atlas.dart';
import 'package:kembara_islam/main.dart';

void main() {
  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(1366, 768),
    Size(768, 1024),
  ]) {
    testWidgets('Semua lapan peta muat pada $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const KembaraApp());
      await tester.pumpAndSettle();
      for (int i = 0; i < 8; i++) {
        final tile = find.byKey(ValueKey('map-$i'));
        expect(tile.hitTestable(), findsOneWidget);
        final rect = tester.getRect(tile);
        expect(rect.bottom, lessThanOrEqualTo(size.height));
        expect(rect.right, lessThanOrEqualTo(size.width));
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.left, greaterThanOrEqualTo(0));
      }
    });
  }
  testWidgets('Pilih Istanbul, zum peta tanpa WebGL dan kembali', (
    tester,
  ) async {
    await tester.pumpWidget(const KembaraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-7')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
    expect(find.text('Istanbul · Uthmaniyah'), findsOneWidget);
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    await tester.tap(find.byTooltip('Zum masuk'));
    await tester.pumpAndSettle();
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1),
    );
    await tester.tap(find.byTooltip('Pandangan asal'));
    await tester.pumpAndSettle();
    expect(viewer.transformationController!.value.isIdentity(), isTrue);
    await tester.tap(find.byTooltip('Semua peta'));
    await tester.pumpAndSettle();
    expect(find.byType(MapArt), findsNWidgets(8));
  });
  testWidgets('Fail peta dan enjin 3D tersedia', (tester) async {
    for (final asset in [
      'assets/scene/index.html',
      'assets/scene/atlas.js',
      for (int i = 1; i <= 8; i++) 'assets/maps/$i.webp',
    ]) {
      expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(0));
    }
  });
}
