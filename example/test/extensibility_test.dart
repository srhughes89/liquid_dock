// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock_example/main.dart';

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
    await tester.pumpAndSettle();
    final sheet = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(find.text(label), 240, scrollable: sheet);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byTooltip('Close settings'),
      -240,
      scrollable: sheet,
    );
    await tester.tap(find.byTooltip('Close settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('game body and resume stay independent', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Games'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('liquid-dock-accessory-body')));
    await tester.pumpAndSettle();
    expect(find.text('Harbor Raid scoreboard'), findsOneWidget);
    expect(find.text('Session paused'), findsOneWidget);
    expect(find.text('Resumed Harbor Raid'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Paused · Round 3'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Resume game'));
    await tester.pumpAndSettle();
    expect(find.text('Resumed Harbor Raid'), findsOneWidget);
    expect(find.text('Session active'), findsOneWidget);
  });

  testWidgets('mission progress can be circular or horizontal', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Mission'));
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    await choose(tester, 'Several missions');
    expect(find.text('5 active missions'), findsOneWidget);
    expect(find.text('3 running · 1 paused · 1 review'), findsOneWidget);
    expect(find.byKey(const Key('mission-review-badge')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mission-fleet-count')));
    await tester.pumpAndSettle();
    expect(find.text('Active missions'), findsOneWidget);
    await tester.tap(find.text('Chart the lantern route'));
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('3 items in the cart'), findsWidgets);
  });
}
