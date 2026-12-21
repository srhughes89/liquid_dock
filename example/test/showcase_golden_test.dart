@Tags(['golden'])
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock_example/main.dart';

import 'settle.dart';

void main() {
  testWidgets('interactive controls', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await settlePlayground(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/example_controls.png'),
    );
  });

  testWidgets('wide layout', (tester) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LiquidDockExampleApp());
    await settlePlayground(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/example_wide.png'),
    );
  });
}
