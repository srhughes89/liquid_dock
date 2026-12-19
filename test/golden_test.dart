@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Future<void> pumpScene(
    WidgetTester tester, {
    required Size size,
    required String name,
    LiquidDockTheme theme = const LiquidDockTheme.light(),
    LiquidDockStyle style = LiquidDockStyle.glass,
    LiquidDockController? controller,
    Widget? top,
    Widget? trailing,
    bool wideBackground = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: ColoredBox(
            color: const Color(0xFF102027),
            child: Stack(
              children: [
                Column(
                  children: [
                    for (final color in const [
                      Color(0xFFC45C26),
                      Color(0xFF2F6B4F),
                      Color(0xFFD8C3A5),
                      Color(0xFF6B3FA0),
                    ])
                      Expanded(child: ColoredBox(color: color)),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: wideBackground ? size.width - 40 : 360,
                    child: LiquidDock(
                      controller: controller,
                      items: items,
                      theme: theme,
                      style: style,
                      topAccessory: top,
                      trailing: trailing,
                      clearance: LiquidDockClearance.includeSafeInset,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('expanded glass light', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'glass_light',
      theme: const LiquidDockTheme.light(),
    );
  });

  testWidgets('expanded glass dark', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'glass_dark',
      theme: const LiquidDockTheme.dark(),
    );
  });

  testWidgets('collapsed glass', (tester) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'glass_collapsed',
      theme: const LiquidDockTheme.dark(),
      controller: controller,
    );
  });

  testWidgets('plain navigation', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'plain',
      style: LiquidDockStyle.plain,
      theme: const LiquidDockTheme.light(),
    );
  });

  testWidgets('trailing accessory', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'trailing',
      theme: const LiquidDockTheme.dark(),
      trailing: const Center(child: Text('Action')),
    );
  });

  testWidgets('top accessory', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 280),
      name: 'top',
      theme: const LiquidDockTheme.dark(),
      top: const Center(child: Text('Top')),
    );
  });

  testWidgets('both accessories', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 280),
      name: 'both',
      theme: const LiquidDockTheme.dark(),
      top: const Center(child: Text('Top')),
      trailing: const Center(child: Text('Action')),
    );
  });

  testWidgets('expanded trailing content', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    controller.selectTrailing(expanded: true);
    addTearDown(controller.dispose);
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'trailing_expanded',
      theme: const LiquidDockTheme.dark(),
      controller: controller,
      trailing: const Center(child: Text('Expanded accessory')),
    );
  });

  testWidgets('opaque fallback', (tester) async {
    await pumpScene(
      tester,
      size: const Size(400, 240),
      name: 'opaque',
      theme: const LiquidDockTheme.opaqueLight(),
    );
  });

  testWidgets('narrow screen', (tester) async {
    await pumpScene(
      tester,
      size: const Size(220, 240),
      name: 'narrow',
      theme: const LiquidDockTheme.dark(),
      trailing: const Center(child: Text('Go')),
    );
  });

  Future<void> pumpUniform(
    WidgetTester tester, {
    required String name,
    required LiquidDockController controller,
  }) async {
    const size = Size(400, 280);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: ColoredBox(
            color: const Color(0xFFF3F0EA),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 360,
                child: LiquidDock(
                  controller: controller,
                  items: items,
                  theme: const LiquidDockTheme.light(),
                  topAccessory: const Center(child: Text('Cart')),
                  trailing: const Center(child: Text('Search')),
                  clearance: LiquidDockClearance.includeSafeInset,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('light uniform expanded surfaces', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await pumpUniform(
      tester,
      name: 'surface_light_expanded',
      controller: controller,
    );
  });

  testWidgets('light uniform minimized surfaces', (tester) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await pumpUniform(
      tester,
      name: 'surface_light_minimized',
      controller: controller,
    );
  });

  testWidgets('wide screen', (tester) async {
    await pumpScene(
      tester,
      size: const Size(840, 280),
      name: 'wide',
      theme: const LiquidDockTheme.dark(),
      wideBackground: true,
      top: const Center(child: Text('Top')),
      trailing: const Center(child: Text('Action')),
    );
  });
}
