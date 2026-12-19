import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  double rowChildWidth(WidgetTester tester, int index) {
    final row = tester.renderObject<RenderFlex>(
      find.byKey(const Key('liquid-dock-row')),
    );
    RenderBox? child;
    var current = 0;
    row.visitChildren((node) {
      if (current == index) {
        child = node as RenderBox;
      }
      current += 1;
    });
    return child!.size.width;
  }

  int rowChildCount(WidgetTester tester) {
    final row = tester.renderObject<RenderFlex>(
      find.byKey(const Key('liquid-dock-row')),
    );
    var count = 0;
    row.visitChildren((_) => count += 1);
    return count;
  }

  Widget host(
    Widget child, {
    double keyboard = 0,
    bool rtl = false,
    bool disableAnimations = true,
  }) {
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: disableAnimations,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 360, child: child),
        ),
      ),
    );
  }

  testWidgets('plain ignores scroll and manual collapse', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          style: LiquidDockStyle.plain,
          minimize: LiquidDockMinimize.onScrollDown,
        ),
      ),
    );
    controller.handleScroll(40, 12);
    controller.collapse();
    await tester.pump();
    expect(controller.scrollCollapsed, isFalse);
    expect(controller.minimize, LiquidDockMinimize.onScrollDown);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
  });

  testWidgets('minimized liquid returns after plain', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(LiquidDock(controller: controller, items: items)),
    );
    controller.collapse();
    await tester.pump();
    expect(controller.scrollCollapsed, isTrue);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          style: LiquidDockStyle.plain,
        ),
      ),
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(controller.minimize, LiquidDockMinimize.onScrollDown);
    await tester.pumpWidget(
      host(LiquidDock(controller: controller, items: items)),
    );
    expect(controller.scrollCollapsed, isTrue);
    expect(controller.minimizationSuspended, isFalse);
  });

  testWidgets('plain search is a destination cell', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          style: LiquidDockStyle.plain,
          trailing: const LiquidSearchPill(),
        ),
      ),
    );
    expect(find.byType(EditableText), findsNothing);
    expect(find.text('Search'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    expect(controller.trailingSelected, isTrue);
    expect(controller.selectedIndex, 0);
    expect(find.byType(EditableText), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('keyboard dismiss keeps the query and the selection', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget dock({required double keyboard}) {
      return host(
        LiquidDock(
          controller: controller,
          items: items,
          hideTopAccessoryWhenKeyboardOpen: true,
          topAccessory: const Text('Now playing'),
          trailing: LiquidSearchPill(
            focusNode: focus,
            autofocusOnSelect: true,
            hint: 'Find',
          ),
        ),
        keyboard: keyboard,
      );
    }

    await tester.pumpWidget(dock(keyboard: 0));
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pumpWidget(dock(keyboard: 320));
    await tester.pump();
    expect(controller.trailingSelected, isTrue);
    expect(controller.trailingExpanded, isTrue);
    expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('liquid-dock-trailing-slot'))).width,
      greaterThan(240),
    );
    expect(find.text('Now playing', skipOffstage: false), findsOneWidget);
    final dismiss = tester.getSize(find.bySemanticsLabel('Dismiss keyboard'));
    expect(dismiss.width, greaterThanOrEqualTo(44));
    await tester.tap(find.bySemanticsLabel('Dismiss keyboard'));
    await tester.pumpWidget(dock(keyboard: 0));
    await tester.pump();
    expect(controller.trailingSelected, isTrue);
    expect(find.text('harbor'), findsOneWidget);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.text('H'), findsOneWidget);
    expect(focus.hasFocus, isFalse);
  });

  testWidgets(
    'keyboard collapse restores search chrome before the inset is zero',
    (tester) async {
      final controller = LiquidDockController(itemCount: 3);
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      Widget dock({required double keyboard, bool rtl = false}) {
        return host(
          LiquidDock(
            controller: controller,
            items: items,
            hideTopAccessoryWhenKeyboardOpen: true,
            topAccessory: const Text('Now playing'),
            trailing: LiquidSearchPill(
              focusNode: focus,
              autofocusOnSelect: true,
              hint: 'Find',
            ),
          ),
          keyboard: keyboard,
          rtl: rtl,
        );
      }

      Future<void> expectPartialRestore({
        required double open,
        required bool rtl,
      }) async {
        await tester.pumpWidget(dock(keyboard: 0, rtl: rtl));
        await tester.tap(find.bySemanticsLabel('Search'));
        await tester.pump();
        await tester.enterText(find.byType(EditableText), 'harbor');
        await tester.pumpWidget(dock(keyboard: open, rtl: rtl));
        await tester.pump();
        await tester.pump();
        expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
        expect(rowChildWidth(tester, 0), lessThan(1));
        final openTrailing = tester
            .getSize(find.byKey(const Key('liquid-dock-trailing-slot')))
            .width;
        await tester.pumpWidget(dock(keyboard: open / 2, rtl: rtl));
        await tester.pump();
        expect(controller.trailingSelected, isTrue);
        expect(find.text('harbor'), findsOneWidget);
        expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
        expect(find.text('Now playing'), findsOneWidget);
        final cluster = rowChildWidth(tester, 0);
        expect(cluster, greaterThan(8));
        final dismiss = rowChildWidth(tester, rowChildCount(tester) - 1);
        expect(dismiss, greaterThan(8));
        expect(dismiss, lessThan(44));
        final trailing = tester
            .getSize(find.byKey(const Key('liquid-dock-trailing-slot')))
            .width;
        expect(trailing, lessThan(openTrailing));
        expect(trailing, greaterThan(120));
        await tester.pumpWidget(dock(keyboard: open, rtl: rtl));
        await tester.pump();
        expect(rowChildWidth(tester, 0), lessThan(1));
        expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
        await tester.pumpWidget(dock(keyboard: 0, rtl: rtl));
        await tester.pump();
        expect(rowChildWidth(tester, 0), greaterThan(40));
        expect(find.bySemanticsLabel('Dismiss keyboard'), findsNothing);
        expect(find.text('Now playing'), findsOneWidget);
        expect(find.text('harbor'), findsOneWidget);
        expect(controller.selectedIndex, 0);
        expect(controller.trailingSelected, isTrue);
        controller.clearTrailing();
        await tester.pump();
      }

      await expectPartialRestore(open: 320, rtl: false);
      await expectPartialRestore(open: 280, rtl: true);
    },
  );

  testWidgets('an interrupted keyboard transition follows the inset', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    Widget dock(double keyboard) {
      return host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const LiquidSearchPill(
            autofocusOnSelect: true,
            hint: 'Find',
          ),
        ),
        keyboard: keyboard,
      );
    }

    await tester.pumpWidget(dock(0));
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pumpWidget(dock(320));
    await tester.pump();
    await tester.pumpWidget(dock(160));
    await tester.pump();
    final half = rowChildWidth(tester, 0);
    await tester.pumpWidget(dock(240));
    await tester.pump();
    final reopened = rowChildWidth(tester, 0);
    expect(reopened, lessThan(half));
    expect(reopened, greaterThan(0));
    expect(find.text('harbor'), findsOneWidget);
    expect(controller.trailingSelected, isTrue);
    await tester.pumpWidget(dock(0));
    await tester.pump();
    expect(rowChildWidth(tester, 0), greaterThan(40));
    await tester.pumpWidget(dock(80));
    await tester.pump();
    expect(rowChildWidth(tester, 0), lessThan(1));
    expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
    expect(find.text('harbor'), findsOneWidget);
    await tester.pumpWidget(dock(200));
    await tester.pump();
    expect(rowChildWidth(tester, 0), lessThan(1));
    await tester.pumpWidget(dock(100));
    await tester.pump();
    expect(rowChildWidth(tester, 0), greaterThan(8));
    expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
    expect(controller.trailingSelected, isTrue);
  });

  testWidgets('keyboard collapse follows the inset while motion is enabled', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    Widget dock(double keyboard) {
      return host(
        LiquidDock(
          controller: controller,
          items: items,
          hideTopAccessoryWhenKeyboardOpen: true,
          topAccessory: const Text('Now playing'),
          trailing: const LiquidSearchPill(
            autofocusOnSelect: true,
            hint: 'Find',
          ),
        ),
        keyboard: keyboard,
        disableAnimations: false,
      );
    }

    await tester.pumpWidget(dock(0));
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pumpWidget(dock(320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(rowChildWidth(tester, 0), lessThan(1));
    await tester.pumpWidget(dock(160));
    await tester.pump();
    expect(rowChildWidth(tester, 0), greaterThan(8));
    expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.text('harbor'), findsOneWidget);
    await tester.pumpWidget(dock(0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(rowChildWidth(tester, 0), greaterThan(40));
    expect(find.bySemanticsLabel('Dismiss keyboard'), findsNothing);
    expect(controller.trailingSelected, isTrue);
    expect(controller.selectedIndex, 0);
  });

  testWidgets('indicator gradient is painted', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          theme: const LiquidDockTheme.dark().copyWith(
            indicatorGradient: LinearGradient(
              colors: [Color(0x2EFFFFFF), Color(0x1FFFFFFF)],
            ),
            indicatorDuration: Duration.zero,
          ),
        ),
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byKey(const Key('liquid-dock-selection-indicator')),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(box.decoration, isA<BoxDecoration>());
    expect((box.decoration as BoxDecoration).gradient, isNotNull);
  });

  testWidgets('two-stage search does not open the keyboard by itself', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: LiquidSearchPill(focusNode: focus, hint: 'Find'),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    expect(controller.trailingExpanded, isTrue);
    expect(focus.hasFocus, isFalse);
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });
}
