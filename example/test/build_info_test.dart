// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock_example/build_info.dart';
import 'package:liquid_dock_example/main.dart';

import 'settle.dart';

void main() {
  testWidgets('build info names the version, commit, and application', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PlaygroundBuildScreen()));

    expect(find.text('Build info'), findsOneWidget);
    expect(find.text('Liquid Dock'), findsOneWidget);
    expect(find.text(playgroundVersion), findsOneWidget);
    expect(find.text(playgroundCommit), findsOneWidget);
    expect(find.text('dev.srhughes.liquid_dock.playground'), findsOneWidget);
    expect(find.text('Media, Game, Mission, and Lab'), findsOneWidget);
    expect(playgroundCommit, hasLength(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the playground opens the build information screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LiquidDockExampleApp());
    await tester.pump();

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
    await settlePlayground(tester);
    await tester.tap(find.text('Build info'));
    await settlePlayground(tester);

    expect(find.text(playgroundCommit), findsOneWidget);
    expect(find.text('Media, Game, Mission, and Lab'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
