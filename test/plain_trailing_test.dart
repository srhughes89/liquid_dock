import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  List<LiquidDockItem> itemsFor(int count) {
    const labels = ['Home', 'Library', 'Create', 'Notes', 'Activity'];
    const icons = ['H', 'L', 'C', 'N', 'A'];
    return [
      for (var index = 0; index < count; index++)
        LiquidDockItem(label: labels[index], icon: Text(icons[index])),
    ];
  }

  Widget host(Widget dock) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(400, 800)),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 360, child: dock),
        ),
      ),
    );
  }

  Future<void> pumpPlain(
    WidgetTester tester, {
    required LiquidDockController controller,
    required int count,
    required LiquidDockTheme theme,
    required Widget trailing,
  }) async {
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: itemsFor(count),
          style: LiquidDockStyle.plain,
          theme: theme,
          trailing: trailing,
        ),
      ),
    );
  }

  for (final theme in [
    const LiquidDockTheme.light(),
    const LiquidDockTheme.dark(),
  ]) {
    for (final count in [2, 5]) {
      testWidgets(
        'plain generic trailing aligns as a destination cell in ${theme.brightness.name} with $count destinations',
        (tester) async {
          final controller = LiquidDockController(itemCount: count);
          addTearDown(controller.dispose);
          var taps = 0;
          await pumpPlain(
            tester,
            controller: controller,
            count: count,
            theme: theme,
            trailing: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                taps += 1;
                controller.selectTrailing();
              },
              child: const Center(child: Text('Go')),
            ),
          );

          final bar = tester.getRect(
            find.byKey(const Key('liquid-dock-plain-bar')),
          );
          final homeIcon = tester.getRect(find.text('H'));
          final action = tester.getRect(find.text('Go'));
          expect(bar.contains(action.center), isTrue);
          expect(action.center.dy, closeTo(homeIcon.center.dy, 1.5));
          expect(
            tester.getSize(find.byKey(const Key('liquid-dock-row'))).width,
            bar.width,
          );

          await tester.tap(find.text('Go'));
          await tester.pump();
          expect(taps, 1);
          expect(controller.trailingSelected, isTrue);
          expect(controller.selectedIndex, 0);
        },
      );

      testWidgets(
        'plain search stays a destination cell in ${theme.brightness.name} with $count destinations',
        (tester) async {
          final controller = LiquidDockController(itemCount: count);
          addTearDown(controller.dispose);
          await pumpPlain(
            tester,
            controller: controller,
            count: count,
            theme: theme,
            trailing: const LiquidSearchPill(),
          );

          expect(find.text('Search'), findsOneWidget);
          expect(find.byType(EditableText), findsNothing);
          final bar = tester.getRect(
            find.byKey(const Key('liquid-dock-plain-bar')),
          );
          final home = tester.getRect(find.text('Home'));
          final search = tester.getRect(find.text('Search'));
          expect(bar.contains(search.center), isTrue);
          expect(search.center.dy, greaterThan(bar.center.dy));
          expect(home.center.dy, greaterThan(bar.center.dy));

          await tester.tap(find.bySemanticsLabel('Search'));
          await tester.pump();
          expect(controller.trailingSelected, isTrue);
          expect(controller.selectedIndex, 0);
          expect(find.byType(EditableText), findsNothing);
        },
      );
    }
  }

  testWidgets('liquid generic trailing stays a separate floating slot', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: itemsFor(3),
          trailing: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.selectTrailing,
            child: const Center(child: Text('Go')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('liquid-dock-plain-bar')), findsNothing);
    final slot = tester.getRect(
      find.byKey(const Key('liquid-dock-trailing-slot')),
    );
    final action = tester.getRect(find.text('Go'));
    expect(slot.contains(action.center), isTrue);
    expect(slot.width, closeTo(slot.height, 1));

    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(controller.trailingSelected, isTrue);
    expect(controller.selectedIndex, 0);
  });
}
