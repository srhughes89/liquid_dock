// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';
import 'package:liquid_dock_example/guides/keyboard.dart';
import 'package:liquid_dock_example/guides/stacked_keyboard.dart';

void main() {
  const inset = 280.0;

  Future<void> pumpWithKeyboard(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: inset);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(app);
    await tester.pump();
  }

  testWidgets('unpadded scaffold bar stays at the scaffold bottom', (
    tester,
  ) async {
    await pumpWithKeyboard(
      tester,
      const MaterialApp(
        home: Scaffold(
          body: SizedBox.expand(),
          bottomNavigationBar: SizedBox(height: 56, child: Text('bar')),
        ),
      ),
    );
    expect(tester.getRect(find.text('bar')).bottom, 900);
  });

  testWidgets('scaffold example lifts the dock by the keyboard inset once', (
    tester,
  ) async {
    await pumpWithKeyboard(tester, const KeyboardGuideApp());
    final dock = tester.getRect(find.byType(LiquidDock));
    expect(dock.bottom, 900 - inset);
  });

  testWidgets('stacked dock lifts by the keyboard inset once', (tester) async {
    await pumpWithKeyboard(tester, const StackedKeyboardApp());
    final dock = tester.getRect(find.byType(LiquidDock));
    expect(dock.bottom, 900 - inset);
  });

  testWidgets('keyboard dismiss keeps Search selected', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const KeyboardGuideApp());
    await tester.pump();
    await tester.tap(find.byType(LiquidSearchPill));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'harbor');
    tester.view.viewInsets = const FakeViewPadding(bottom: inset);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Dismiss keyboard'));
    await tester.pumpAndSettle();
    final dock = tester.widget<LiquidDock>(find.byType(LiquidDock));
    expect(dock.controller!.trailingSelected, isTrue);
    expect(find.text('Results for harbor'), findsOneWidget);
  });

  testWidgets('search dismiss restores the previous destination', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const KeyboardGuideApp());
    await tester.pump();
    await tester.tap(find.byType(LiquidSearchPill));
    await tester.pumpAndSettle();
    final search = tester.state<LiquidSearchPillState>(
      find.byType(LiquidSearchPill),
    );
    search.dismiss();
    await tester.pumpAndSettle();
    final dock = tester.widget<LiquidDock>(find.byType(LiquidDock));
    expect(dock.controller!.trailingSelected, isFalse);
    expect(dock.controller!.selectedIndex, 0);
  });
}
