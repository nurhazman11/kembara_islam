import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/atlas.dart';
import 'package:kembara_islam/main.dart';
import 'package:kembara_islam/scene.dart';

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
    await tester.pumpAndSettle();
    expect(find.text('Istanbul · Uthmaniyah'), findsOneWidget);
    expect(find.text('Bandar 3D tidak dapat dibuka.'), findsOneWidget);
    expect(find.byType(MapArt), findsNothing);
    await tester.tap(find.text('Peta asal'));
    await tester.pumpAndSettle();
    expect(find.byType(MapArt), findsOneWidget);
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
  testWidgets('Zum manual, seret atlas dan lihat semua peta semula', (
    tester,
  ) async {
    await tester.pumpWidget(const KembaraApp());
    await tester.pumpAndSettle();
    final atlas = find.byKey(const ValueKey('atlas-view'));
    final camera = tester
        .widget<InteractiveViewer>(atlas)
        .transformationController!;
    expect(camera.value.isIdentity(), isTrue);
    await tester.tap(find.byTooltip('Zum masuk atlas'));
    await tester.pumpAndSettle();
    expect(camera.value.entry(0, 0), greaterThan(1));
    final x = camera.value.entry(0, 3);
    await tester.drag(atlas, const Offset(65, 0));
    await tester.pumpAndSettle();
    expect(camera.value.entry(0, 3), greaterThan(x));
    await tester.tap(find.byTooltip('Lihat semua peta'));
    await tester.pumpAndSettle();
    expect(camera.value.isIdentity(), isTrue);
  });

  testWidgets(
    'Setiap kerajaan memulakan 3D pada bingkai pertama tanpa ilustrasi',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const KembaraApp());
      await tester.pumpAndSettle();
      final camera = tester
          .widget<InteractiveViewer>(find.byKey(const ValueKey('atlas-view')))
          .transformationController!;
      for (var i = 0; i < places.length; i++) {
        await tester.tap(find.byKey(ValueKey('map-$i')));
        await tester.pump();
        final scene = tester.widget<SceneView>(find.byType(SceneView));
        expect(scene.index, i);
        expect(camera.value.isIdentity(), isTrue);
        expect(
          find.byWidgetPredicate(
            (w) => w is MapArt && !w.thumbnail,
            skipOffstage: false,
          ),
          findsNothing,
        );
        await tester.pumpAndSettle();
        expect(find.text('Misi'), i == 0 ? findsOneWidget : findsNothing);
        await tester.tap(find.byTooltip('Semua peta'));
        await tester.pumpAndSettle();
        expect(find.byType(MapArt), findsNWidgets(8));
      }
    },
  );

  testWidgets('Pratonton misi Umayyah hanya dibuka atas permintaan', (
    tester,
  ) async {
    await tester.pumpWidget(const KembaraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-0')));
    await tester.pumpAndSettle();
    expect(find.text('Rahsia Mozek Emas'), findsNothing);
    await tester.tap(find.text('Misi'));
    await tester.pumpAndSettle();
    expect(find.text('Rahsia Mozek Emas'), findsOneWidget);
    expect(find.text('1. Cari tiga petunjuk'), findsOneWidget);
    expect(find.text('2. Sambung mozek'), findsOneWidget);
    // Small screens may only build the last item when the list scrolls.
    final lastStage = find.text('3. Teka ibu kota');
    await tester.scrollUntilVisible(
      lastStage,
      180,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(lastStage.hitTestable(), findsOneWidget);
    await tester.tap(find.text('Kembali ke peta'));
    await tester.pumpAndSettle();
    expect(find.text('Rahsia Mozek Emas'), findsNothing);
    expect(find.text('Damsyik · Umayyah'), findsOneWidget);
  });
}
