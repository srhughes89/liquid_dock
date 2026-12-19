import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Widget host(Widget child, {double keyboard = 0}) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: true,
        ),
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (context) {
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(width: 360, child: child),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> openSearch(
    WidgetTester tester, {
    required LiquidDockController controller,
    required FocusNode focus,
    required TextEditingController text,
    String query = '',
    double keyboard = 320,
  }) async {
    Widget dock(double inset) {
      return host(
        LiquidDock(
          controller: controller,
          items: items,
          hideClusterWhenKeyboardOpen: true,
          hideTopAccessoryWhenKeyboardOpen: true,
          topAccessory: const Text('Now playing'),
          trailing: LiquidSearchPill(
            textController: text,
            focusNode: focus,
            autofocusOnSelect: true,
            hint: 'Find',
          ),
        ),
        keyboard: inset,
      );
    }

    await tester.pumpWidget(dock(0));
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    if (query.isNotEmpty) {
      await tester.enterText(find.byType(EditableText), query);
      await tester.pump();
    }
    await tester.pumpWidget(dock(keyboard));
    await tester.pump();
    expect(controller.trailingSelected, isTrue);
    expect(controller.selectedIndex, 0);
  }

  Rect fieldRect(WidgetTester tester) {
    return tester.getRect(find.byKey(const Key('liquid-dock-search-field')));
  }

  testWidgets(
    'initial Search activation focuses the field and opens the keyboard',
    (tester) async {
      final controller = LiquidDockController(itemCount: 3);
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final text = TextEditingController();
      addTearDown(text.dispose);
      await openSearch(
        tester,
        controller: controller,
        focus: focus,
        text: text,
      );
      expect(find.text('Find'), findsOneWidget);
      expect(controller.trailingSelected, isTrue);
    },
  );

  testWidgets(
    'a tap anywhere in the Search field reopens the keyboard after Back hides it',
    (tester) async {
      final controller = LiquidDockController(itemCount: 3);
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final text = TextEditingController();
      addTearDown(text.dispose);

      Future<void> expectReopen({
        required String query,
        required Offset Function(Rect field) point,
      }) async {
        await openSearch(
          tester,
          controller: controller,
          focus: focus,
          text: text,
          query: query,
        );
        tester.testTextInput.hide();
        await tester.pumpWidget(
          host(
            LiquidDock(
              controller: controller,
              items: items,
              hideClusterWhenKeyboardOpen: true,
              hideTopAccessoryWhenKeyboardOpen: true,
              topAccessory: const Text('Now playing'),
              trailing: LiquidSearchPill(
                textController: text,
                focusNode: focus,
                autofocusOnSelect: true,
                hint: 'Find',
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.testTextInput.isVisible, isFalse);
        expect(controller.trailingSelected, isTrue);
        expect(text.text, query);
        final field = fieldRect(tester);
        await tester.tapAt(point(field));
        await tester.pump();
        expect(focus.hasFocus, isTrue);
        expect(tester.testTextInput.isVisible, isTrue);
        expect(text.text, query);
        expect(controller.trailingSelected, isTrue);
        expect(controller.selectedIndex, 0);
        expect(find.text('Now playing'), findsOneWidget);
        focus.unfocus();
        controller.clearTrailing();
        text.clear();
        await tester.pump();
      }

      await expectReopen(
        query: '',
        point: (field) => Offset(field.center.dx, field.top + 4),
      );
      await expectReopen(
        query: 'harbor',
        point: (field) => Offset(field.right - 72, field.center.dy),
      );
      await expectReopen(
        query: 'harbor',
        point: (field) => Offset(field.left + 16, field.center.dy),
      );
    },
  );

  testWidgets(
    'the dock dismiss control still lets a later field tap reopen the keyboard',
    (tester) async {
      final controller = LiquidDockController(itemCount: 3);
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final text = TextEditingController(text: 'harbor');
      addTearDown(text.dispose);
      await openSearch(
        tester,
        controller: controller,
        focus: focus,
        text: text,
        query: 'harbor',
      );
      await tester.tap(find.bySemanticsLabel('Dismiss keyboard'));
      await tester.pump();
      await tester.pumpWidget(
        host(
          LiquidDock(
            controller: controller,
            items: items,
            hideClusterWhenKeyboardOpen: true,
            trailing: LiquidSearchPill(
              textController: text,
              focusNode: focus,
              autofocusOnSelect: true,
              hint: 'Find',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(focus.hasFocus, isFalse);
      expect(text.text, 'harbor');
      final field = fieldRect(tester);
      await tester.tapAt(Offset(field.center.dx, field.top + 4));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
      expect(text.text, 'harbor');
      expect(controller.trailingSelected, isTrue);
    },
  );

  testWidgets(
    'a field tap reopens the keyboard while the inset is still collapsing',
    (tester) async {
      final controller = LiquidDockController(itemCount: 3);
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final text = TextEditingController();
      addTearDown(text.dispose);
      await openSearch(
        tester,
        controller: controller,
        focus: focus,
        text: text,
        query: 'harbor',
      );
      tester.testTextInput.hide();
      await tester.pumpWidget(
        host(
          LiquidDock(
            controller: controller,
            items: items,
            hideClusterWhenKeyboardOpen: true,
            trailing: LiquidSearchPill(
              textController: text,
              focusNode: focus,
              autofocusOnSelect: true,
              hint: 'Find',
            ),
          ),
          keyboard: 160,
        ),
      );
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      final field = fieldRect(tester);
      await tester.tapAt(Offset(field.right - 72, field.top + 4));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
      expect(text.text, 'harbor');
      expect(controller.trailingSelected, isTrue);
    },
  );

  testWidgets('clear still empties the query without leaving Search', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final text = TextEditingController();
    addTearDown(text.dispose);
    await openSearch(
      tester,
      controller: controller,
      focus: focus,
      text: text,
      query: 'harbor',
    );
    await tester.tap(find.bySemanticsLabel('Clear search'));
    await tester.pump();
    expect(text.text, isEmpty);
    expect(controller.trailingSelected, isTrue);
    expect(focus.hasFocus, isTrue);
  });
}
