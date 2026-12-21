// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';
import 'package:liquid_dock_example/main.dart';

import 'settle.dart';

void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await tester.pump();
  }

  testWidgets('each media destination shows its own page', (tester) async {
    await pump(tester);
    expect(find.text('Listening room'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await settlePlayground(tester);
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Nothing saved yet. Add a recording.'), findsOneWidget);

    await tester.tap(find.text('Radio'));
    await settlePlayground(tester);
    expect(find.text('Morning harbor'), findsOneWidget);
    expect(find.text('Listening room'), findsNothing);
  });

  testWidgets('plain and liquid keep the same destination', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Library'));
    await settlePlayground(tester);
    await tester.tap(find.byTooltip('Settings'));
    await settlePlayground(tester);
    await tester.tap(find.text('Plain'));
    await settlePlayground(tester);
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Nothing saved yet. Add a recording.'), findsOneWidget);
    expect(find.text('Search'), findsWidgets);

    await tester.tap(find.text('Liquid'));
    await settlePlayground(tester);
    expect(find.text('Nothing saved yet. Add a recording.'), findsOneWidget);
    expect(find.text('Search recordings'), findsNothing);
  });

  testWidgets('search filters the catalog and clear restores it', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidSearchPill),
        matching: find.bySemanticsLabel('Search'),
      ),
    );
    await settlePlayground(tester);
    expect(find.text('Search recordings'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'lantern');
    await settlePlayground(tester);
    expect(find.text('Lantern hour'), findsWidgets);
    expect(find.text('North hall · live recording · 42 minutes'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Clear search'));
    await settlePlayground(tester);
    expect(find.text('Evening session'), findsWidgets);
  });

  testWidgets('media actions and the player body change visible state', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Play'));
    await tester.pump();
    expect(find.text('Playing'), findsOneWidget);
    expect(find.bySemanticsLabel('Pause'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Add to library'));
    await tester.pump();
    expect(find.text('Saved Evening session'), findsOneWidget);
    await tester.tap(find.text('Library'));
    await settlePlayground(tester);
    expect(find.text('Evening session'), findsWidgets);

    await tester.tap(find.text('Home'));
    await settlePlayground(tester);
    await tester.tap(find.bySemanticsLabel('Rewind 30 seconds'));
    await tester.pump();
    expect(find.text('Position 1:45'), findsOneWidget);

    await tester.tap(find.byKey(const Key('liquid-dock-accessory-body')));
    await settlePlayground(tester);
    expect(find.text('Now playing'), findsOneWidget);
    await tester.tap(find.text('Forward 30 seconds'));
    await tester.pump();
    expect(find.text('Position 2:15'), findsWidgets);
    await tester.tap(find.byType(BackButton));
    await settlePlayground(tester);
    expect(find.text('Listening room'), findsOneWidget);
    expect(find.text('Position 2:15'), findsOneWidget);
  });

  testWidgets('games and missions open and update', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Games'));
    await settlePlayground(tester);
    await tester.tap(find.text('Table'));
    await settlePlayground(tester);
    expect(find.text('Harbor Raid'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Resume game'));
    await settlePlayground(tester);
    expect(find.text('Resumed Harbor Raid'), findsWidgets);
    await tester.tap(find.byType(BackButton));
    await settlePlayground(tester);
    expect(find.text('Table'), findsWidgets);

    await tester.tap(find.text('Mission'));
    await settlePlayground(tester);
    await tester.tap(find.bySemanticsLabel('Pause mission'));
    await tester.pump();
    expect(find.text('Mission paused'), findsOneWidget);
    await tester.tap(find.text('Projects'));
    await settlePlayground(tester);
    expect(find.text('Archive the west wing'), findsOneWidget);
    expect(find.text('Measure the tide marks'), findsNothing);
  });
}
