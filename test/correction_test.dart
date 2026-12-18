import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Widget host(Widget child, {double keyboard = 0, bool rtl = false}) {
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: true,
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
