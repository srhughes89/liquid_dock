import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Widget frame(Widget child) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(400, 800)),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 360, child: child),
        ),
      ),
    );
  }

  testWidgets('plain rendering skips the backdrop filter', (tester) async {
    await tester.pumpWidget(
      frame(const LiquidDock(items: items, style: LiquidDockStyle.plain)),
    );
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('glass rendering clips a backdrop filter', (tester) async {
    await tester.pumpWidget(frame(const LiquidDock(items: items)));
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byType(ClipRRect), findsWidgets);
  });

  testWidgets('opaque fallback skips blur', (tester) async {
    await tester.pumpWidget(
      frame(
        const LiquidDock(items: items, theme: LiquidDockTheme.opaqueDark()),
      ),
    );
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('icons-only keeps the semantic label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      frame(
        const LiquidDock(
          items: items,
          labelVisibility: LiquidDockLabelVisibility.iconsOnly,
        ),
      ),
    );
    expect(find.text('Home'), findsNothing);
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the selection indicator moves and can be interrupted', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    await tester.pumpWidget(
      frame(LiquidDock(items: items, controller: controller)),
    );
    final start = tester.getTopLeft(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    controller.selectItem(2);
    await tester.pump();
    final early = tester.getTopLeft(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    expect(early.dx, closeTo(start.dx, 1));
    controller.selectItem(1);
    await tester.pump(const Duration(milliseconds: 300));
    final settled = tester.getTopLeft(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    expect(settled.dx, greaterThan(start.dx));
    expect(controller.selectedIndex, 1);
    controller.dispose();
  });

  testWidgets('reduced motion jumps the indicator', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    await tester.pumpWidget(
      frame(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: LiquidDock(items: items, controller: controller),
        ),
      ),
    );
    controller.selectItem(2);
    await tester.pump();
    final jumped = tester.getTopLeft(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    final home = tester.getTopLeft(find.text('Home'));
    expect(jumped.dx, greaterThan(home.dx));
    controller.dispose();
  });

  testWidgets('glass accessories each sample the backdrop', (tester) async {
    await tester.pumpWidget(
      frame(
        const LiquidDock(
          items: items,
          topAccessory: SizedBox(height: 20, child: Text('Top')),
          trailing: Text('Action'),
        ),
      ),
    );
    expect(find.byType(BackdropFilter), findsNWidgets(3));
  });

  testWidgets('a style change keeps the selected destination', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    controller.selectItem(2);
    await tester.pumpWidget(
      frame(LiquidDock(items: items, controller: controller)),
    );
    await tester.pumpWidget(
      frame(
        LiquidDock(
          items: items,
          controller: controller,
          style: LiquidDockStyle.plain,
        ),
      ),
    );
    expect(controller.selectedIndex, 2);
    expect(controller.scrollCollapsed, isFalse);
    controller.dispose();
  });
}
