import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';
import 'package:liquid_dock/src/rendering/dock_plate.dart';

void main() {
  const background = Color(0xFFF3F0EA);
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Future<void> pumpDock(
    WidgetTester tester, {
    required LiquidDockTheme theme,
    LiquidDockController? controller,
    bool searchSelected = false,
  }) async {
    tester.view.physicalSize = const Size(400, 280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dockController = controller ?? LiquidDockController(itemCount: 3);
    if (controller == null) {
      addTearDown(dockController.dispose);
    }
    if (searchSelected) {
      dockController.selectTrailing(expanded: true);
    }
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RepaintBoundary(
            key: const Key('surface-plate'),
            child: ColoredBox(
              color: background,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: 360,
                  child: LiquidDock(
                    controller: dockController,
                    items: items,
                    theme: theme,
                    topAccessory: const Center(child: Text('Cart')),
                    trailing: const Center(child: Text('Search')),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<ui.Image> snapshot(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('surface-plate')),
    );
    final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 3));
    return image!;
  }

  Future<void> expectRoundedShadows(WidgetTester tester) async {
    final image = await snapshot(tester);
    final data = await tester.runAsync(
      () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    final bytes = data!.buffer.asUint8List();
    final origin = tester.getTopLeft(find.byKey(const Key('surface-plate')));
    int luminance(Offset point) {
      final x = point.dx.round().clamp(0, image.width - 1);
      final y = point.dy.round().clamp(0, image.height - 1);
      final i = (y * image.width + x) * 4;
      return (bytes[i] + bytes[i + 1] + bytes[i + 2]) ~/ 3;
    }

    final backgroundLuminance = luminance(const Offset(12, 12));
    final plates = find.byType(DockPlate);
    expect(plates, findsWidgets);
    for (final element in plates.evaluate()) {
      final box = element.renderObject! as RenderBox;
      final rect = (box.localToGlobal(Offset.zero) & box.size).shift(-origin);
      final corners = <Offset>[
        Offset(rect.left + 1, rect.top + 1),
        Offset(rect.right - 1, rect.top + 1),
        Offset(rect.left + 1, rect.bottom - 1),
        Offset(rect.right - 1, rect.bottom - 1),
      ];
      for (final corner in corners) {
        final sample = luminance(corner * 3);
        expect(
          (sample - backgroundLuminance).abs(),
          lessThan(8),
          reason: 'bounding-box corner $corner stayed rectangular on $rect',
        );
      }
      final shadow = luminance(Offset(rect.center.dx, rect.bottom + 4) * 3);
      expect(
        shadow,
        lessThan(backgroundLuminance - 12),
        reason: 'rounded shadow missing under $rect',
      );
    }
  }

  testWidgets('expanded light surfaces keep rounded shadows', (tester) async {
    await pumpDock(tester, theme: const LiquidDockTheme.light());
    await expectRoundedShadows(tester);
  });

  testWidgets('minimized light surfaces keep rounded shadows', (tester) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await pumpDock(
      tester,
      theme: const LiquidDockTheme.light(),
      controller: controller,
    );
    await expectRoundedShadows(tester);
  });

  testWidgets('search-selected surfaces keep rounded shadows', (tester) async {
    await pumpDock(
      tester,
      theme: const LiquidDockTheme.light(),
      searchSelected: true,
    );
    await expectRoundedShadows(tester);
  });

  testWidgets('dark surfaces keep rounded shadows', (tester) async {
    await pumpDock(tester, theme: const LiquidDockTheme.dark());
    await expectRoundedShadows(tester);
  });

  testWidgets('opaque surfaces keep rounded shadows', (tester) async {
    await pumpDock(tester, theme: const LiquidDockTheme.opaqueLight());
    await expectRoundedShadows(tester);
  });
}
