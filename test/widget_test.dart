import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kembara_islam/atlas.dart';
import 'package:kembara_islam/main.dart';
import 'package:kembara_islam/journey.dart';
import 'package:kembara_islam/scene.dart';

void main() {
  testWidgets('Atlas berkongsi satu kanvas dan pulih tanpa WebGL', (t) async {
    await t.pumpWidget(const MaterialApp(home: AtlasPage()));
    expect(t.widget<SceneView>(find.byType(SceneView)).index, -1);
    // The widget test host has no Android WebView. All stops stay accessible.
    await t.pumpAndSettle();
    expect(find.byType(SceneView), findsNothing);
    expect(find.byKey(const ValueKey('map-7')).hitTestable(), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('map-1')));
    await t.pumpAndSettle();
    expect(find.text('Baghdad · Abbasiyah'), findsOneWidget);
    await t.tap(find.byTooltip('Semua peta'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-7')).hitTestable(), findsOneWidget);
  });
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
      await tester.tap(find.byKey(const ValueKey('start-journey')));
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
  testWidgets('Cuba semula paparan 3D tanpa kehilangan akses kepada misi', (
    tester,
  ) async {
    await tester.pumpWidget(const KembaraApp());
    await tester.tap(find.byKey(const ValueKey('start-journey')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-7')));
    await tester.pumpAndSettle();
    expect(find.text('Istanbul · Uthmaniyyah'), findsOneWidget);
    expect(find.text('CP 1/5 · Bazar'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsNothing);
    await tester.tap(find.text('Cuba semula'));
    await tester.pump();
    expect(tester.widget<SceneView>(find.byType(SceneView)).index, 7);
    await tester.pumpAndSettle();
    expect(find.text('CP 1/5 · Bazar'), findsOneWidget);
    await tester.tap(find.byTooltip('Semua peta'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-7')).hitTestable(), findsOneWidget);
  });
  testWidgets('Butang kembali sistem memulihkan atlas yang dizum', (t) async {
    await t.pumpWidget(const KembaraApp());
    await t.tap(find.byKey(const ValueKey('start-journey')));
    await t.pumpAndSettle();
    final atlas = find.byKey(const ValueKey('atlas-view'));
    final camera = t.widget<InteractiveViewer>(atlas).transformationController!;
    await t.tap(find.byTooltip('Zum masuk atlas'));
    await t.pumpAndSettle();
    expect(camera.value.entry(0, 0), greaterThan(1));
    await t.tap(find.byKey(const ValueKey('map-2')));
    await t.pumpAndSettle();
    expect(find.byTooltip('Semua peta'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(camera.value.isIdentity(), isTrue);
    expect(find.byKey(const ValueKey('map-7')).hitTestable(), findsOneWidget);
  });
  testWidgets('Enjin 3D tersedia tanpa fail peta 2D', (tester) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(
      manifest.listAssets().where((a) => a.startsWith('assets/maps/')),
      isEmpty,
    );
    for (final asset in [
      'assets/scene/index.html',
      'assets/scene/atlas.js',
      'assets/atlas/sea.webp',
      'assets/atlas/sea_tall.webp',
    ]) {
      expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(0));
    }
  });
  testWidgets('Zum manual, seret atlas dan lihat semua peta semula', (
    tester,
  ) async {
    await tester.pumpWidget(const KembaraApp());
    await tester.tap(find.byKey(const ValueKey('start-journey')));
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
      await tester.tap(find.byKey(const ValueKey('start-journey')));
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
        expect(find.text('Peta asal'), findsNothing);
        expect(find.byTooltip('Peta asal'), findsNothing);
        await tester.pumpAndSettle();
        expect(find.text('Cuba semula'), findsOneWidget);
        expect(find.byType(InteractiveViewer), findsNothing);
        expect(
          find.text('Misi'),
          JourneyProgress.keys.containsKey(i) ? findsOneWidget : findsNothing,
        );
        await tester.tap(find.byTooltip('Semua peta'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('map-7')).hitTestable(),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets('Buku Umayyah boleh ditutup tanpa meninggalkan Damsyik', (
    tester,
  ) async {
    await tester.pumpWidget(const KembaraApp());
    await tester.tap(find.byKey(const ValueKey('start-journey')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('map-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nota'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang ke Damsyik!'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali ke peta'));
    await tester.pumpAndSettle();
    expect(find.text('Damsyik · Umayyah'), findsOneWidget);
    await tester.tap(find.text('Misi'));
    await tester.pumpAndSettle();
    expect(find.text('Laluan Damsyik'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stop-1')));
    await tester.pumpAndSettle();
    expect(find.text('Rahsia Mozek Emas'), findsOneWidget);
  });
}
