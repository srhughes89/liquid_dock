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

  testWidgets('plain expanded trailing stays wide enough for search', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      frame(
        LiquidDock(
          controller: controller,
          items: items,
          style: LiquidDockStyle.plain,
          trailing: const Text('Search field'),
        ),
      ),
    );
    controller.selectTrailing(expanded: true);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('liquid-dock-trailing-slot')), findsNothing);
    expect(find.text('Search field'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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

  testWidgets('a minimized circle can hide the inner indicator', (
    tester,
  ) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      frame(
        LiquidDock(
          items: items,
          controller: controller,
          theme: const LiquidDockTheme.dark().copyWith(
            compactIndicator: LiquidDockCompactIndicator.hidden,
          ),
        ),
      ),
    );
    expect(
      find.byKey(const Key('liquid-dock-selection-indicator')),
      findsNothing,
    );
    await tester.pumpWidget(
      frame(
        LiquidDock(
          items: items,
          controller: controller,
          theme: const LiquidDockTheme.dark(),
        ),
      ),
    );
    expect(
      find.byKey(const Key('liquid-dock-selection-indicator')),
      findsOneWidget,
    );
    await tester.pumpWidget(
      frame(
        LiquidDock(
          items: items,
          controller: controller,
          theme: const LiquidDockTheme.dark().copyWith(
            compactIndicator: LiquidDockCompactIndicator.visible,
          ),
        ),
      ),
    );
    expect(
      find.byKey(const Key('liquid-dock-selection-indicator')),
      findsOneWidget,
    );
    controller.expand();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('liquid-dock-selection-indicator')),
      findsOneWidget,
    );
  });

  testWidgets('the selection indicator nearly fills the cluster', (
    tester,
  ) async {
    await tester.pumpWidget(
      frame(const LiquidDock(items: items, theme: LiquidDockTheme.dark())),
    );
    final indicator = tester.getSize(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    final row = tester.getSize(find.byKey(const Key('liquid-dock-row')));
    expect(indicator.height, greaterThan(row.height * 0.75));
    expect(indicator.width, greaterThan(row.width / 5));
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

  testWidgets('collapse animates and then matches the metrics formula', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    const theme = LiquidDockTheme.light();
    await tester.pumpWidget(
      frame(LiquidDock(items: items, controller: controller, theme: theme)),
    );
    final expanded = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: LiquidDockClusterPresentation.expanded,
      topAccessoryVisible: false,
    );
    expect(tester.getSize(find.byType(LiquidDock)).height, expanded.extent);
    controller.collapse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final compact = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: LiquidDockClusterPresentation.compact,
      topAccessoryVisible: false,
    );
    final mid = tester.getSize(find.byType(LiquidDock)).height;
    expect(mid, lessThan(expanded.extent));
    expect(mid, greaterThan(compact.extent));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(LiquidDock)).height, compact.extent);
    controller.dispose();
  });

  testWidgets('disabled minimization stays expanded while scrolling', (
    tester,
  ) async {
    final controller = LiquidDockController(
      itemCount: 3,
      minimize: LiquidDockMinimize.disabled,
    );
    const theme = LiquidDockTheme.light();
    await tester.pumpWidget(
      frame(LiquidDock(items: items, controller: controller, theme: theme)),
    );
    final before = tester.getSize(find.byType(LiquidDock)).height;
    controller.handleScroll(40, 20);
    await tester.pumpAndSettle();
    expect(controller.scrollCollapsed, isFalse);
    expect(tester.getSize(find.byType(LiquidDock)).height, before);
    controller.collapse();
    await tester.pumpAndSettle();
    expect(controller.scrollCollapsed, isTrue);
    controller.handleScroll(0, -30);
    await tester.pumpAndSettle();
    expect(controller.scrollCollapsed, isTrue);
    controller.dispose();
  });

  testWidgets('a narrow dock does not overflow', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(200, 400)),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 180,
              child: LiquidDock(
                items: items,
                topAccessory: const Text('Top'),
                trailing: const Text('Action'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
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

  testWidgets('surface overrides keep independent blur', (tester) async {
    await tester.pumpWidget(
      frame(
        LiquidDock(
          items: items,
          topAccessory: const Text('Top'),
          trailing: const Text('Action'),
          theme: const LiquidDockTheme.dark().copyWith(
            clusterSurface: LiquidDockSurface(blurSigma: 50, fillOpacity: 0.86),
            trailingSurface: LiquidDockSurface(
              blurSigma: 30,
              fillOpacity: 0.78,
            ),
            topSurface: LiquidDockSurface(plated: false),
          ),
        ),
      ),
    );

    final filters = tester.widgetList<BackdropFilter>(
      find.byType(BackdropFilter),
    );
    final sigmas = filters.map((filter) => filter.filter.toString()).toList();
    expect(sigmas.where((sigma) => sigma.contains('50')), isNotEmpty);
    expect(sigmas.where((sigma) => sigma.contains('30')), isNotEmpty);
    expect(filters.length, 2);
    expect(find.text('Top'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('indicator duration is a theme setting', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      frame(
        LiquidDock(
          controller: controller,
          items: items,
          theme: const LiquidDockTheme.dark().copyWith(
            indicatorDuration: Duration(milliseconds: 100),
          ),
        ),
      ),
    );
    final start = tester.getTopLeft(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    controller.selectItem(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final settled = tester.getTopLeft(
      find.byKey(const Key('liquid-dock-selection-indicator')),
    );
    expect(settled.dx, greaterThan(start.dx + 20));
  });
}
