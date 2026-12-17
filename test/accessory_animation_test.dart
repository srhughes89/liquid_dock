import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const labels = ['Home', 'Library', 'Create', 'Search', 'Activity'];

  List<LiquidDockItem> itemsFor(int count) {
    return [
      for (var index = 0; index < count; index++)
        LiquidDockItem(label: labels[index], icon: Text(labels[index][0])),
    ];
  }

  Widget host({
    required int count,
    Widget? trailing,
    Widget? top,
    LiquidDockController? controller,
    double width = 360,
    TextDirection direction = TextDirection.ltr,
    TextScaler textScaler = TextScaler.noScaling,
    bool reduced = false,
    LiquidDockStyle style = LiquidDockStyle.glass,
    LiquidDockTheme theme = const LiquidDockTheme.light(),
  }) {
    return Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQueryData(
          size: Size(width + 40, 800),
          textScaler: textScaler,
          disableAnimations: reduced,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: width,
            child: LiquidDock(
              items: itemsFor(count),
              controller: controller,
              trailing: trailing,
              topAccessory: top,
              theme: theme,
              style: style,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> expectRowFits(WidgetTester tester) async {
    Object? error;
    do {
      error = tester.takeException();
      expect(error, isNull);
    } while (error != null);
    final row = tester.renderObject<RenderFlex>(
      find.byKey(const Key('liquid-dock-row')),
    );
    var sum = 0.0;
    row.visitChildren((child) {
      sum += (child as RenderBox).size.width;
    });
    expect(sum, lessThanOrEqualTo(row.constraints.maxWidth + 0.01));
  }

  Future<void> sample(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 16);
    var elapsed = Duration.zero;
    while (elapsed < total) {
      await tester.pump(step);
      elapsed += step;
      await expectRowFits(tester);
    }
  }

  testWidgets('showing the trailing slot stays inside the row', (tester) async {
    const theme = LiquidDockTheme.light();
    await tester.pumpWidget(host(count: 3, theme: theme));
    await tester.pump();
    await expectRowFits(tester);

    await tester.pumpWidget(
      host(count: 3, theme: theme, trailing: const Text('Action')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await expectRowFits(tester);
    final mid = tester
        .getSize(find.byKey(const Key('liquid-dock-trailing-slot')))
        .width;
    expect(mid, greaterThan(8));
    await tester.pumpAndSettle();
    await expectRowFits(tester);
    final row = tester.getRect(find.byKey(const Key('liquid-dock-row')));
    final slot = tester.getRect(
      find.byKey(const Key('liquid-dock-trailing-slot')),
    );
    expect(slot.right, closeTo(row.right, 1));
  });

  testWidgets('minimized controls sit on opposite sides', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        count: 3,
        controller: controller,
        trailing: const Text('Action'),
        top: const Text('Top'),
      ),
    );
    await tester.pumpAndSettle();
    controller.collapse();
    await tester.pumpAndSettle();
    await expectRowFits(tester);
    final row = tester.getRect(find.byKey(const Key('liquid-dock-row')));
    final slot = tester.getRect(
      find.byKey(const Key('liquid-dock-trailing-slot')),
    );
    final home = tester.getRect(find.text('H'));
    expect(slot.right, closeTo(row.right, 1));
    expect(home.left, lessThan(row.center.dx));
    expect(find.text('Top'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Top')).dx, greaterThan(home.left));
    expect(tester.getTopLeft(find.text('Top')).dx, lessThan(slot.left));
    final top = tester.getRect(find.text('Top'));
    expect(top.center.dy, greaterThan(row.top));
    expect(top.center.dy, lessThan(row.bottom));
  });

  testWidgets('the top accessory travels into the row', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        count: 3,
        controller: controller,
        trailing: const Text('Action'),
        top: const Text('Top'),
      ),
    );
    await tester.pumpAndSettle();
    final before = tester.getRect(find.text('Top'));
    controller.collapse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await expectRowFits(tester);
    final mid = tester.getRect(find.text('Top'));
    expect(mid.top, greaterThan(before.top - 1));
    await tester.pumpAndSettle();
    await expectRowFits(tester);
    final row = tester.getRect(find.byKey(const Key('liquid-dock-row')));
    final settled = tester.getRect(find.text('Top'));
    expect(settled.center.dy, greaterThan(row.top));
    expect(settled.center.dy, lessThan(row.bottom));
  });

  testWidgets('plain compact keeps the top accessory above the bar', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        count: 3,
        controller: controller,
        top: const Text('Top'),
        style: LiquidDockStyle.plain,
      ),
    );
    controller.collapse();
    await tester.pumpAndSettle();
    await expectRowFits(tester);
    final row = tester.getRect(find.byKey(const Key('liquid-dock-row')));
    expect(
      tester.getRect(find.text('Top')).bottom,
      lessThanOrEqualTo(row.top + 1),
    );
  });

  testWidgets('expanded trailing keeps the previous destination', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    controller.selectItem(1);
    await tester.pumpWidget(
      host(count: 3, controller: controller, trailing: const Text('Search')),
    );
    controller.selectTrailing(expanded: true);
    await tester.pumpAndSettle();
    await expectRowFits(tester);
    expect(controller.selectedIndex, 1);
    expect(
      controller.clusterPresentation,
      LiquidDockClusterPresentation.compact,
    );
    expect(find.text('L'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    final library = tester.getTopLeft(find.text('L'));
    final search = tester.getTopLeft(find.text('Search'));
    expect(library.dx, lessThan(search.dx));
  });

  testWidgets('interrupted accessory changes stay inside the row', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(host(count: 3, controller: controller));
    await tester.pumpWidget(
      host(
        count: 3,
        controller: controller,
        trailing: const Text('Action'),
        top: const Text('Top'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 30));
    await expectRowFits(tester);
    controller.selectTrailing(expanded: true);
    await tester.pump(const Duration(milliseconds: 20));
    await expectRowFits(tester);
    controller.clearTrailing();
    controller.collapse();
    await tester.pumpWidget(host(count: 5, controller: controller));
    await sample(tester, const Duration(milliseconds: 80));
    await tester.pumpWidget(
      host(
        count: 2,
        controller: controller,
        width: 96,
        trailing: const Text('Action'),
        textScaler: const TextScaler.linear(1.8),
      ),
    );
    await sample(tester, const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    await expectRowFits(tester);
  });

  testWidgets('narrow, scaled, rtl, and reduced-motion rows fit', (
    tester,
  ) async {
    const theme = LiquidDockTheme.light();
    for (final count in [2, 3, 4, 5]) {
      for (final width in [72.0, 120.0, 180.0, 360.0]) {
        await tester.pumpWidget(
          host(
            count: count,
            width: width,
            theme: theme,
            trailing: const Text('Action'),
            top: const Text('Top'),
            textScaler: const TextScaler.linear(1.8),
          ),
        );
        await tester.pump();
        await expectRowFits(tester);
        await tester.pumpWidget(
          host(
            count: count,
            width: width,
            theme: theme,
            textScaler: const TextScaler.linear(1.8),
          ),
        );
        await sample(tester, const Duration(milliseconds: 48));
      }
    }

    await tester.pumpWidget(
      host(
        count: 4,
        direction: TextDirection.rtl,
        theme: theme,
        trailing: const Text('Action'),
      ),
    );
    await tester.pumpAndSettle();
    await expectRowFits(tester);
    expect(
      tester.getTopLeft(find.text('Action')).dx,
      lessThan(tester.getTopLeft(find.text('Home')).dx),
    );

    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(count: 3, controller: controller, reduced: true),
    );
    controller.collapse();
    await tester.pumpWidget(
      host(
        count: 3,
        controller: controller,
        reduced: true,
        trailing: const Text('Action'),
        style: LiquidDockStyle.plain,
      ),
    );
    await tester.pump();
    await expectRowFits(tester);
  });

  testWidgets('max width keeps the dock narrower than the parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        count: 3,
        width: 800,
        theme: const LiquidDockTheme.dark().copyWith(maxWidth: 420),
      ),
    );
    await tester.pump();
    expect(
      tester.getSize(find.byKey(const Key('liquid-dock-row'))).width,
      lessThanOrEqualTo(420),
    );
    await expectRowFits(tester);
  });
}
