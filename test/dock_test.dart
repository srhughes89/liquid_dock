import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

List<LiquidDockItem> sampleItems() {
  return const [
    LiquidDockItem(label: 'Home', icon: Text('H'), selectedIcon: Text('HS')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];
}

Widget host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  EdgeInsets padding = EdgeInsets.zero,
  TextScaler textScaler = TextScaler.noScaling,
  bool disableAnimations = false,
  bool loosen = false,
}) {
  final directed = Directionality(textDirection: direction, child: child);
  return MediaQuery(
    data: MediaQueryData(
      padding: padding,
      textScaler: textScaler,
      disableAnimations: disableAnimations,
    ),
    child: loosen
        ? Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(width: 360, child: directed),
          )
        : directed,
  );
}

void main() {
  testWidgets('rendered height matches the metrics formula', (tester) async {
    const theme = LiquidDockTheme.light();
    final expected = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: LiquidDockClusterPresentation.expanded,
      topAccessoryVisible: true,
      bottomSafeInset: 20,
      textScaler: const TextScaler.linear(2),
    );
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: sampleItems(),
          theme: theme,
          clearance: LiquidDockClearance.reportSafeInset,
          topAccessory: const Text('Accessory'),
        ),
        padding: const EdgeInsets.only(bottom: 20),
        textScaler: const TextScaler.linear(2),
        loosen: true,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(LiquidDock)).height, expected.extent);
    expect(find.text('Library'), findsOneWidget);
  });

  testWidgets('includeSafeInset adds the inset to the box', (tester) async {
    const theme = LiquidDockTheme.dark();
    final expected = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: LiquidDockClusterPresentation.expanded,
      topAccessoryVisible: false,
      bottomSafeInset: 16,
      clearance: LiquidDockClearance.includeSafeInset,
    );
    await tester.pumpWidget(
      host(
        const LiquidDock(
          items: [
            LiquidDockItem(label: 'Home', icon: Text('H')),
            LiquidDockItem(label: 'Library', icon: Text('L')),
          ],
          theme: theme,
          clearance: LiquidDockClearance.includeSafeInset,
        ),
        padding: const EdgeInsets.only(bottom: 16),
        loosen: true,
      ),
    );
    expect(tester.getSize(find.byType(LiquidDock)).height, expected.extent);
  });

  testWidgets(
    'external controller survives the dock and an owned one does not',
    (tester) async {
      final external = LiquidDockController(itemCount: 3);
      await tester.pumpWidget(
        host(LiquidDock(items: sampleItems(), controller: external)),
      );
      await tester.pumpWidget(host(const SizedBox.shrink()));
      expect(external.isDisposed, isFalse);

      await tester.pumpWidget(host(LiquidDock(items: sampleItems())));
      final owned = LiquidDock.of(tester.element(find.text('Home')));
      await tester.pumpWidget(host(const SizedBox.shrink()));
      expect(owned.isDisposed, isTrue);
      external.dispose();
    },
  );

  testWidgets('replacing the controller detaches the previous one', (
    tester,
  ) async {
    final first = LiquidDockController(itemCount: 3);
    final second = LiquidDockController(itemCount: 3);
    await tester.pumpWidget(
      host(LiquidDock(items: sampleItems(), controller: first)),
    );
    first.selectItem(2);
    await tester.pumpWidget(
      host(LiquidDock(items: sampleItems(), controller: second)),
    );
    expect(first.isDisposed, isFalse);
    expect(second.selectedIndex, 0);
    second.handleScroll(30, 8);
    expect(first.scrollCollapsed, isFalse);
    expect(second.scrollCollapsed, isTrue);
    await tester.pumpWidget(host(const SizedBox.shrink()));
    first.dispose();
    second.dispose();
  });

  testWidgets('two docks keep independent controllers', (tester) async {
    final first = LiquidDockController(itemCount: 3);
    final second = LiquidDockController(itemCount: 3);
    await tester.pumpWidget(
      host(
        Column(
          children: [
            LiquidDock(items: sampleItems(), controller: first),
            LiquidDock(items: sampleItems(), controller: second),
          ],
        ),
      ),
    );
    first.selectItem(2);
    await tester.pump();
    expect(second.selectedIndex, 0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(host(const SizedBox.shrink()));
    first.dispose();
    second.dispose();
  });

  testWidgets('style and minimization changes keep the destination', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    Future<void> pump(LiquidDockStyle style, LiquidDockMinimize minimize) {
      return tester.pumpWidget(
        host(
          LiquidDock(
            items: sampleItems(),
            controller: controller,
            style: style,
            minimize: minimize,
          ),
        ),
      );
    }

    await pump(LiquidDockStyle.glass, LiquidDockMinimize.onScrollDown);
    controller.selectItem(1);
    await tester.pump();
    controller.collapse();
    expect(controller.scrollCollapsed, isTrue);
    await pump(LiquidDockStyle.plain, LiquidDockMinimize.onScrollDown);
    expect(controller.selectedIndex, 1);
    expect(controller.minimize, LiquidDockMinimize.onScrollDown);
    expect(controller.scrollCollapsed, isTrue);
    expect(controller.minimizationSuspended, isTrue);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    controller.collapse();
    controller.handleScroll(80, 12);
    expect(controller.scrollCollapsed, isTrue);
    await pump(LiquidDockStyle.glass, LiquidDockMinimize.onScrollDown);
    expect(controller.minimizationSuspended, isFalse);
    expect(controller.scrollCollapsed, isTrue);
    expect(controller.minimize, LiquidDockMinimize.onScrollDown);
    controller.dispose();
  });

  testWidgets('trailing selection is not an item index', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: sampleItems(),
          controller: controller,
          trailing: Builder(
            builder: (context) {
              return GestureDetector(
                onTap: () => LiquidDock.of(context).selectTrailing(),
                child: const Text('Action'),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Action'));
    await tester.pump();
    expect(controller.selectedIndex, 0);
    expect(controller.trailingSelected, isTrue);
    expect(
      controller.clusterPresentation,
      LiquidDockClusterPresentation.compact,
    );
    controller.clearTrailing();
    await tester.pump();
    expect(controller.selectedIndex, 0);
    expect(find.text('Home'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('keyboard activation selects a destination', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    await tester.pumpWidget(
      host(LiquidDock(items: sampleItems(), controller: controller)),
    );
    Focus.of(tester.element(find.text('Library'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(controller.selectedIndex, 1);
    controller.dispose();
  });

  testWidgets('reduced motion resolves to zero durations', (tester) async {
    Duration? minimize;
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: sampleItems(),
          style: LiquidDockStyle.plain,
          plainBuilder: (context, scope) {
            minimize = scope.motion.minimize;
            return const SizedBox.shrink();
          },
        ),
        disableAnimations: true,
      ),
    );
    expect(minimize, Duration.zero);
  });

  testWidgets('rtl places the trailing slot at the start edge', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(items: sampleItems(), trailing: const Text('Action')),
        direction: TextDirection.rtl,
      ),
    );
    final action = tester.getTopLeft(find.text('Action'));
    final home = tester.getTopLeft(find.text('Home'));
    expect(action.dx, lessThan(home.dx));
  });

  testWidgets('legacy Material and Cupertino apps can host the dock', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LiquidDock(items: sampleItems())),
      ),
    );
    expect(find.text('Create'), findsOneWidget);
    await tester.pumpWidget(
      CupertinoApp(home: LiquidDock(items: sampleItems())),
    );
    expect(find.text('Create'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('public library does not import design systems or upstream names', () {
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    const forbidden = [
      'package:flutter/material.dart',
      'package:flutter/cupertino.dart',
      'package:material_ui/',
      'package:cupertino_ui/',
      'liquid_tabbar_minimize',
      'forceCustomBar',
      'UiKitView',
      'sfSymbol',
      'ActionButtonConfig',
      'SwiftLiquid',
      'flutter_riverpod',
    ];
    final combined = sources.map((file) => file.readAsStringSync()).join('\n');
    for (final name in forbidden) {
      expect(combined.contains(name), isFalse, reason: name);
    }
  });
}
