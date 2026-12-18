import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  testWidgets('selection follows an item id when the list is reordered', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    const first = [
      LiquidDockItem(id: 'home', label: 'Home', icon: Text('H')),
      LiquidDockItem(id: 'library', label: 'Library', icon: Text('L')),
      LiquidDockItem(id: 'radio', label: 'Radio', icon: Text('R')),
    ];
    const second = [
      LiquidDockItem(id: 'home', label: 'Home', icon: Text('H')),
      LiquidDockItem(id: 'search', label: 'Search', icon: Text('S')),
      LiquidDockItem(id: 'library', label: 'Library', icon: Text('L')),
      LiquidDockItem(id: 'radio', label: 'Radio', icon: Text('R')),
    ];

    Future<void> pump(List<LiquidDockItem> items) {
      return tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: LiquidDock(controller: controller, items: items),
        ),
      );
    }

    await pump(first);
    await tester.tap(find.text('Library'));
    await tester.pump();
    expect(controller.selectedIndex, 1);

    await pump(second);
    await tester.pump();
    expect(controller.selectedIndex, 2);
    expect(controller.selection.selectedIndex, 2);
  });

  testWidgets('a trailing selection keeps its destination when ids move', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    const first = [
      LiquidDockItem(id: 'home', label: 'Home', icon: Text('H')),
      LiquidDockItem(id: 'library', label: 'Library', icon: Text('L')),
      LiquidDockItem(id: 'radio', label: 'Radio', icon: Text('R')),
    ];
    const second = [
      LiquidDockItem(id: 'library', label: 'Library', icon: Text('L')),
      LiquidDockItem(id: 'home', label: 'Home', icon: Text('H')),
      LiquidDockItem(id: 'radio', label: 'Radio', icon: Text('R')),
    ];

    Future<void> pump(List<LiquidDockItem> items) {
      return tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: LiquidDock(
            controller: controller,
            items: items,
            trailing: const Text('Search'),
          ),
        ),
      );
    }

    await pump(first);
    await tester.tap(find.text('Library'));
    await tester.pump();
    controller.selectTrailing(expanded: true);
    await tester.pump();

    await pump(second);
    await tester.pump();
    expect(controller.trailingSelected, isTrue);
    expect(controller.selectedIndex, 0);
  });

  testWidgets('the accessory body and its action are independent', (
    tester,
  ) async {
    var body = 0;
    var action = 0;
    final controller = LiquidDockController(itemCount: 2);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: LiquidDock(
          controller: controller,
          items: const [
            LiquidDockItem(label: 'Home', icon: Text('H')),
            LiquidDockItem(label: 'Library', icon: Text('L')),
          ],
          topAccessory: LiquidMediaPill(
            title: 'Evening session',
            subtitle: 'North hall',
            onPressed: () => body++,
            onPlayPause: () => action++,
            placePrimaryLast: true,
            accessoryActions: [
              LiquidAccessoryAction(
                icon: const Text('Add'),
                label: 'Add to library',
                onPressed: () => action += 10,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Evening session'));
    await tester.pump();
    expect(body, 1);
    expect(action, 0);

    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(body, 1);
    expect(action, 10);

    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pump();
    expect(body, 1);
    expect(action, 11);

    controller.collapse();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evening session'));
    await tester.pump();
    expect(body, 2);
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pump();
    expect(action, 12);
    expect(find.text('Add'), findsNothing);
  });

  test('the minimized indicator is visible unless an app hides it', () {
    expect(
      const LiquidDockTheme.dark().compactIndicator,
      LiquidDockCompactIndicator.visible,
    );
    expect(
      const LiquidDockTheme.light().compactIndicator,
      LiquidDockCompactIndicator.visible,
    );
    expect(
      const LiquidDockTheme.dark()
          .copyWith(compactIndicator: LiquidDockCompactIndicator.hidden)
          .compactIndicator,
      LiquidDockCompactIndicator.hidden,
    );
  });
}
