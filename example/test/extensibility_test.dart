// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock_example/main.dart';

import 'settle.dart';

void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await tester.pump();
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    final sheet = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(find.text(label), 240, scrollable: sheet);
    await settlePlayground(tester);
    await tester.tap(find.text(label));
    await settlePlayground(tester);
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
  }

  testWidgets('game body and resume stay independent', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Games'));
    await settlePlayground(tester);
    await tester.tap(find.byKey(const Key('liquid-dock-accessory-body')));
    await settlePlayground(tester);
    expect(find.text('Harbor Raid scoreboard'), findsOneWidget);
    expect(find.text('Session paused'), findsOneWidget);
    expect(find.text('Resumed Harbor Raid'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await settlePlayground(tester);
    expect(find.text('Paused · Round 3 on the western quay'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Resume game'));
    await settlePlayground(tester);
    expect(find.text('Resumed Harbor Raid'), findsOneWidget);
    expect(find.text('Session active'), findsOneWidget);
  });

  testWidgets('mission progress can be circular or horizontal', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Mission'));
    await settlePlayground(tester);
    expect(find.text('62%'), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('liquid-dock-progress'))),
      matchesSemantics(value: '62 percent'),
    );

    await choose(tester, 'Horizontal progress');
    expect(find.text('62%'), findsNothing);
    final bar = tester.getSize(find.byKey(const Key('liquid-dock-progress')));
    expect(bar.height, greaterThanOrEqualTo(4));
    expect(bar.width, greaterThan(40));
  });

  testWidgets('several missions open a list and then one mission', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Mission'));
    await settlePlayground(tester);
    await choose(tester, 'Several missions');
    expect(find.text('5 active missions'), findsOneWidget);
    expect(find.text('3 running · 1 paused · 1 review'), findsOneWidget);
    expect(find.byKey(const Key('mission-review-badge')), findsOneWidget);
    expect(find.byKey(const Key('mission-fleet-icon')), findsOneWidget);
    expect(find.byKey(const Key('mission-fleet-count')), findsNothing);
    await tester.tap(find.byKey(const Key('mission-fleet-icon')));
    await settlePlayground(tester);
    expect(find.text('Active missions'), findsOneWidget);
    await tester.tap(find.text('Chart the lantern route'));
    await settlePlayground(tester);
    expect(find.text('Review'), findsWidgets);
    expect(find.text('80 percent. The survey is fictional.'), findsOneWidget);
  });

  testWidgets('the cart body and review action stay independent', (
    tester,
  ) async {
    await pump(tester);
    await choose(tester, 'Cart');
    expect(find.text('3 items in the cart'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cart-review')));
    await tester.pump();
    expect(find.text('Review requested'), findsOneWidget);
    expect(find.text('Cart'), findsNothing);

    await tester.tap(find.byKey(const Key('cart-body')));
    await settlePlayground(tester);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('3 items in the cart'), findsWidgets);
  });

  testWidgets('lab destination count changes the bar and keeps identity', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    final sheet = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('lab-destination-count')),
      400,
      scrollable: sheet,
    );
    expect(
      tester
          .widget<Slider>(find.byKey(const Key('lab-destination-count')))
          .onChanged,
      isNull,
    );
    await tester.scrollUntilVisible(
      find.byTooltip('Close settings'),
      -400,
      scrollable: sheet,
    );
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);

    await tester.tap(find.text('Lab'));
    await settlePlayground(tester);
    expect(find.byKey(const Key('lab-destination')), findsOneWidget);
    expect(find.text('Home desk'), findsOneWidget);
    expect(find.text('Activity'), findsNothing);

    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lab-destination-count')),
      400,
      scrollable: sheet,
    );
    tester
        .widget<Slider>(find.byKey(const Key('lab-destination-count')))
        .onChanged!(5);
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byTooltip('Close settings'),
      -400,
      scrollable: sheet,
    );
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    expect(find.text('Activity'), findsWidgets);
    expect(find.text('Notes'), findsWidgets);
    expect(find.text('Home'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Activity'));
    await settlePlayground(tester);
    expect(find.text('Activity desk'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lab-destination-count')),
      400,
      scrollable: sheet,
    );
    tester
        .widget<Slider>(find.byKey(const Key('lab-destination-count')))
        .onChanged!(3);
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byTooltip('Close settings'),
      -400,
      scrollable: sheet,
    );
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    expect(find.text('Activity'), findsNothing);
    expect(find.text('Create'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lab-destination-count')),
      400,
      scrollable: sheet,
    );
    tester
        .widget<Slider>(find.byKey(const Key('lab-destination-count')))
        .onChanged!(4);
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.widgetWithText(SwitchListTile, 'Search'),
      -400,
      scrollable: sheet,
    );
    await settlePlayground(tester);
    await tester.tap(find.widgetWithText(SwitchListTile, 'Search'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byTooltip('Close settings'),
      -400,
      scrollable: sheet,
    );
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    expect(find.text('Notes'), findsWidgets);
    expect(find.text('Activity'), findsNothing);
    expect(find.text('Search'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.widgetWithText(SwitchListTile, 'Search'),
      400,
      scrollable: sheet,
    );
    await settlePlayground(tester);
    await tester.tap(find.widgetWithText(SwitchListTile, 'Search'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('lab-destination-count')),
      400,
      scrollable: sheet,
    );
    tester
        .widget<Slider>(find.byKey(const Key('lab-destination-count')))
        .onChanged!(5);
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.text('Plain'),
      -400,
      scrollable: sheet,
    );
    await settlePlayground(tester);
    await tester.tap(find.text('Plain'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.byTooltip('Close settings'),
      -400,
      scrollable: sheet,
    );
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Activity'), findsWidgets);
    expect(find.text('Search'), findsWidgets);
    expect(find.byKey(const Key('liquid-dock-plain-bar')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings close stays visible while the list scrolls', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    final sheet = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Build info'),
      400,
      scrollable: sheet,
    );
    expect(find.byTooltip('Close settings'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byTooltip('Close settings')).dy,
      lessThan(120),
    );
    expect(find.widgetWithText(SwitchListTile, 'Reference'), findsNothing);
    expect(find.widgetWithText(SwitchListTile, 'Library'), findsNothing);
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    expect(find.text('Listening room'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings header stays put on a narrow phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await settlePlayground(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    final close = tester.getRect(find.byTooltip('Close settings'));
    final title = tester.getRect(find.text('Settings'));
    expect(close.bottom, lessThanOrEqualTo(640));
    expect(title.bottom, lessThanOrEqualTo(640));
    expect(title.overlaps(close), isFalse);
    final sheet = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.drag(sheet, const Offset(0, -480));
    await settlePlayground(tester);
    expect(tester.getRect(find.byTooltip('Close settings')), close);
    expect(tester.getRect(find.text('Settings')), title);
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    final reopened = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Dark theme'),
      240,
      scrollable: reopened,
    );
    await settlePlayground(tester);
    await tester.tap(find.text('Dark theme'));
    await settlePlayground(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byTooltip('Close settings'), findsOneWidget);
    expect(tester.getRect(find.byTooltip('Close settings')).top, lessThan(200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('lab shows the library list and can scroll', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Lab'));
    await settlePlayground(tester);
    expect(find.text('Harbor catalog'), findsOneWidget);
    expect(find.text('Show library list'), findsNothing);
    expect(find.text('Panel 0'), findsNothing);
    expect(find.text('Collapse'), findsOneWidget);
    expect(find.text('Expand'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('West window'),
      240,
      scrollable: find.byType(Scrollable),
    );
    await settlePlayground(tester);
    expect(find.text('West window'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('caller-painted cart uses light text on its dark surface', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    final sheet = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(find.text('Cart'), 300, scrollable: sheet);
    await settlePlayground(tester);
    await tester.tap(find.text('Cart'));
    await settlePlayground(tester);
    await tester.scrollUntilVisible(
      find.text('Cart paints surface'),
      300,
      scrollable: sheet,
    );
    await settlePlayground(tester);
    await tester.tap(find.text('Cart paints surface'));
    await settlePlayground(tester);
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    final surface = tester.widget<DecoratedBox>(
      find.byKey(const Key('cart-own-surface')),
    );
    expect(
      (surface.decoration as BoxDecoration).color,
      const Color(0xFF2A2622),
    );
    final label = tester.widget<Text>(find.text('3 items in the cart'));
    expect(label.style?.color, const Color(0xFFF7F4EF));
    final review = tester.widget<Text>(find.text('Review'));
    expect(review.style?.color, const Color(0xFFF7F4EF));
    expect(tester.takeException(), isNull);
  });
}
