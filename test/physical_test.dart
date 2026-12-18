import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Widget host(
    Widget child, {
    double keyboard = 0,
    double safeBottom = 0,
    bool rtl = false,
    double textScale = 1,
  }) {
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          padding: EdgeInsets.only(bottom: safeBottom),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 320, child: child),
        ),
      ),
    );
  }

  testWidgets('plain background covers the gesture inset', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          style: LiquidDockStyle.plain,
          clearance: LiquidDockClearance.includeSafeInset,
        ),
        safeBottom: 34,
      ),
    );
    final bar = tester.getRect(find.byKey(const Key('liquid-dock-plain-bar')));
    final dock = tester.getRect(find.byType(LiquidDock));
    final home = tester.getRect(find.text('Home'));
    expect(bar.left, dock.left);
    expect(bar.right, dock.right);
    expect(bar.bottom, dock.bottom);
    expect(home.bottom, lessThan(bar.bottom - 30));
  });

  testWidgets('plain accessory paints a top-rounded surface', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          style: LiquidDockStyle.plain,
          topAccessory: const LiquidAccessoryPill(title: 'Evening session'),
        ),
      ),
    );
    final decoration = _decoration(tester);
    expect(decoration.color, isNotNull);
    expect(decoration.borderRadius, isA<BorderRadius>());
    final radius = decoration.borderRadius! as BorderRadius;
    expect(radius.topLeft.x, greaterThan(0));
    expect(radius.bottomLeft.x, 0);
    expect(find.text('Evening session'), findsOneWidget);
  });

  testWidgets('artwork colors stay out of liquid mode', (tester) async {
    const artwork = LiquidArtworkStyle(background: Color(0xFFB15A2A));
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    Widget dock(LiquidDockStyle style) {
      return host(
        LiquidDock(
          controller: controller,
          items: items,
          style: style,
          topAccessory: const LiquidAccessoryPill(
            title: 'Evening session',
            artworkStyle: artwork,
          ),
        ),
      );
    }

    await tester.pumpWidget(dock(LiquidDockStyle.plain));
    expect(_decoration(tester).color, const Color(0xFFB15A2A));
    await tester.pumpWidget(dock(LiquidDockStyle.glass));
    await tester.pump();
    expect(
      tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .where(
            (box) =>
                box.decoration is BoxDecoration &&
                (box.decoration! as BoxDecoration).color ==
                    const Color(0xFFB15A2A),
          ),
      isEmpty,
    );
    await tester.pumpWidget(dock(LiquidDockStyle.plain));
    await tester.pump();
    expect(_decoration(tester).color, const Color(0xFFB15A2A));
  });

  testWidgets('missing artwork color uses the plain background', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          style: LiquidDockStyle.plain,
          theme: const LiquidDockTheme.dark().copyWith(
            plainBackground: Color(0xFF202124),
          ),
          topAccessory: const LiquidAccessoryPill(
            title: 'Evening session',
            artworkStyle: LiquidArtworkStyle(),
          ),
        ),
      ),
    );
    expect(_decoration(tester).color, const Color(0xFF202124));
  });

  testWidgets('secondary action hides while minimized', (tester) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          topAccessory: LiquidAccessoryPill(
            title: 'Harbor',
            accessoryActions: const [
              LiquidAccessoryAction(
                icon: Text('Add'),
                label: 'Add',
                showWhenMinimized: false,
              ),
              LiquidAccessoryAction.primary(icon: Text('Go'), label: 'Resume'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
    controller.expand();
    await tester.pumpAndSettle();
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('search field keeps its bounds when text appears', (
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
    focus.requestFocus();
    await tester.pump();
    final before = tester.getRect(
      find.byKey(const Key('liquid-dock-search-field')),
    );
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pump();
    final filled = tester.getRect(
      find.byKey(const Key('liquid-dock-search-field')),
    );
    expect(filled, before);
    await tester.tap(find.bySemanticsLabel('Clear search'));
    await tester.pump();
    final cleared = tester.getRect(
      find.byKey(const Key('liquid-dock-search-field')),
    );
    expect(cleared, before);
    expect(find.text('harbor'), findsNothing);
  });

  testWidgets('keyboard dismiss keeps the query', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          hideClusterWhenKeyboardOpen: true,
          trailing: const LiquidSearchPill(
            autofocusOnSelect: true,
            hint: 'Find',
          ),
        ),
        keyboard: 320,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Dismiss keyboard'));
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const LiquidSearchPill(
            autofocusOnSelect: true,
            hint: 'Find',
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('harbor'), findsOneWidget);
    expect(controller.trailingSelected, isTrue);
  });

  testWidgets('narrow large text does not overflow', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          style: LiquidDockStyle.plain,
          topAccessory: const LiquidMediaPill(
            title: 'A very long evening session title',
            subtitle: 'North hall live recording',
            accessoryActions: [
              LiquidAccessoryAction(icon: Text('+'), label: 'Add'),
            ],
          ),
        ),
        textScale: 1.6,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a custom accessory fills the plain container', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          style: LiquidDockStyle.plain,
          theme: const LiquidDockTheme.dark().copyWith(
            plainBackground: Color(0xFF202124),
          ),
          topAccessory: const LiquidDockAccessory(child: Text('Three items')),
        ),
      ),
    );
    final surface = tester.getRect(
      find.byKey(const Key('liquid-dock-plain-accessory-surface')),
    );
    final bar = tester.getRect(find.byKey(const Key('liquid-dock-plain-bar')));
    expect(surface.left, bar.left);
    expect(surface.right, bar.right);
    expect(surface.bottom, bar.top);
    expect(surface.height, greaterThan(40));
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find.byKey(const Key('liquid-dock-plain-accessory-surface')),
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, const Color(0xFF202124));
    final radius = decoration.borderRadius! as BorderRadius;
    expect(radius.topLeft.x, greaterThan(0));
    expect(radius.bottomLeft.x, 0);
    expect(find.text('Three items'), findsOneWidget);
  });

  testWidgets('a caller-owned surface is not wrapped again', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          style: LiquidDockStyle.plain,
          topAccessory: const LiquidDockAccessory(
            useDockSurface: false,
            child: ColoredBox(
              key: Key('owned-surface'),
              color: Color(0xFFE4D3BC),
              child: Text('Own'),
            ),
          ),
        ),
      ),
    );
    expect(
      find.byKey(const Key('liquid-dock-plain-accessory-surface')),
      findsNothing,
    );
    expect(find.byKey(const Key('owned-surface')), findsOneWidget);
    expect(find.text('Own'), findsOneWidget);
  });

  testWidgets('plain navigation hides while the keyboard is open', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3, initialIndex: 1);
    addTearDown(controller.dispose);
    Widget dock({required double keyboard, bool hide = true}) {
      return host(
        LiquidDock(
          controller: controller,
          items: items,
          style: LiquidDockStyle.plain,
          hidePlainNavigationWhenKeyboardOpen: hide,
          topAccessory: const Text('Accessory state'),
        ),
        keyboard: keyboard,
      );
    }

    await tester.pumpWidget(dock(keyboard: 0));
    expect(find.text('Library'), findsOneWidget);
    expect(controller.selectedIndex, 1);
    await tester.pumpWidget(dock(keyboard: 320));
    await tester.pump();
    expect(find.byKey(const Key('liquid-dock-plain-bar')), findsNothing);
    expect(find.text('Accessory state'), findsNothing);
    expect(controller.selectedIndex, 1);
    await tester.pumpWidget(dock(keyboard: 0));
    await tester.pump();
    expect(find.byKey(const Key('liquid-dock-plain-bar')), findsOneWidget);
    expect(find.text('Accessory state', skipOffstage: false), findsOneWidget);
    expect(controller.selectedIndex, 1);

    await tester.pumpWidget(dock(keyboard: 320, hide: false));
    await tester.pump();
    expect(find.byKey(const Key('liquid-dock-plain-bar')), findsOneWidget);
  });

  testWidgets('liquid search stays visible above an open keyboard', (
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
        keyboard: 320,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    focus.requestFocus();
    await tester.pump();
    expect(find.byKey(const Key('liquid-dock-search-field')), findsOneWidget);
    expect(find.bySemanticsLabel('Dismiss keyboard'), findsOneWidget);
    expect(controller.selectedIndex, 0);
    expect(controller.trailingSelected, isTrue);
  });
}

BoxDecoration _decoration(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer).first,
  );
  return box.decoration! as BoxDecoration;
}
