// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';
import 'package:liquid_dock_example/main.dart';

import 'settle.dart';

// Widget tests paint text with the Ahem font, so the golden files show boxes
// instead of glyphs. Running screenshots are captured from macOS and Chrome.

void main() {
  testWidgets('the showcase exposes the dock controls', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await tester.pump();
    expect(find.text('Liquid Dock'), findsOneWidget);
    expect(find.text('Listening room'), findsOneWidget);
    expect(find.text('Media'), findsOneWidget);
    expect(find.text('Games'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    expect(find.text('Plain'), findsOneWidget);
    expect(find.text('Reset to defaults'), findsOneWidget);
    await tester.tap(find.byTooltip('Close settings'));
    await settlePlayground(tester);
    await tester.tap(find.text('Lab'));
    await settlePlayground(tester);
    expect(find.text('Harbor catalog'), findsOneWidget);
    expect(find.textContaining('Content clearance'), findsOneWidget);
    final padding = tester.widget<Padding>(
      find.byKey(const Key('liquid-dock-example-clearance')),
    );
    expect(padding.padding, isA<EdgeInsets>());
    expect((padding.padding as EdgeInsets).bottom, greaterThan(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the media game and mission pages are reachable', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await tester.pump();

    await tester.tap(find.text('Media'));
    await settlePlayground(tester);
    expect(find.text('Listening room'), findsOneWidget);
    expect(find.text('Evening session'), findsWidgets);
    expect(find.text('Find a recording'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidSearchPill),
        matching: find.bySemanticsLabel('Search'),
      ),
    );
    await settlePlayground(tester);
    expect(find.text('Find a recording'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final slot = tester.getSize(
      find.byKey(const Key('liquid-dock-trailing-slot')),
    );
    expect(slot.width, greaterThan(120), reason: 'trailing slot $slot');

    await tester.tap(find.bySemanticsLabel('Home').first);
    await settlePlayground(tester);
    await tester.tap(find.text('Games'));
    await settlePlayground(tester);
    expect(find.text('Harbor Raid'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Mission'));
    await settlePlayground(tester);
    expect(find.text('North pier survey'), findsWidgets);
    expect(find.text('In progress on the outer breakwater'), findsWidgets);
    expect(find.bySemanticsLabel('Pause mission'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        RegExp('North pier survey of the outer breakwater. In progress'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('mission-accessory-title')));
    await settlePlayground(tester);
    expect(find.textContaining('The survey is fictional.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settlePlayground(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Lab'));
    await settlePlayground(tester);
    expect(find.text('Harbor catalog'), findsOneWidget);
  });

  testWidgets('large text keeps the media and mission pages laid out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await settlePlayground(tester);
    expect(find.text('Listening room'), findsOneWidget);
    expect(find.text('Evening session'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Mission'));
    await settlePlayground(tester);
    await tester.tap(find.text('Mission'));
    await settlePlayground(tester);
    expect(find.text('North pier survey'), findsWidgets);
    expect(find.bySemanticsLabel('Pause mission'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
