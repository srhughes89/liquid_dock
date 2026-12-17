// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock_example/main.dart';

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
    expect(find.text('Glass'), findsOneWidget);
    expect(find.text('Plain'), findsOneWidget);
    expect(find.text('Opaque'), findsOneWidget);
    expect(find.text('Panel 0'), findsOneWidget);
    expect(find.textContaining('Content clearance'), findsOneWidget);
    final padding = tester.widget<Padding>(
      find.byKey(const Key('liquid-dock-example-clearance')),
    );
    expect(padding.padding, isA<EdgeInsets>());
    expect((padding.padding as EdgeInsets).bottom, greaterThan(48));
    expect(tester.takeException(), isNull);
  });
}
