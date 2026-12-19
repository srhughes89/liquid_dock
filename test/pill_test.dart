import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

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

  testWidgets('a generic pill keeps its subtitle while minimized', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const Text('Go'),
          topAccessory: const LiquidAccessoryPill(
            title: 'Active task',
            subtitle: 'Step 2 of 4',
            progress: 0.5,
          ),
        ),
      ),
    );
    expect(find.text('Active task'), findsOneWidget);
    expect(find.text('Step 2 of 4'), findsOneWidget);
    controller.collapse();
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom accessory content stays between the circles', (
    tester,
  ) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    var taps = 0;
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const Text('Go'),
          topAccessory: LiquidAccessoryPill(
            onPressed: () => taps += 1,
            child: const Text('Custom note'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final home = tester.getTopLeft(find.text('H'));
    final note = tester.getTopLeft(find.text('Custom note'));
    final trailing = tester.getTopLeft(find.text('Go'));
    expect(note.dx, greaterThan(home.dx));
    expect(note.dx, lessThan(trailing.dx));
    await tester.tap(find.text('Custom note'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search opens beside the previous destination and dismisses', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    final text = TextEditingController();
    final focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    final key = GlobalKey<LiquidSearchPillState>();
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: LiquidSearchPill(
            key: key,
            textController: text,
            focusNode: focus,
            hint: 'Find something',
          ),
        ),
      ),
    );
    expect(controller.selectedIndex, 0);
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(controller.selectedIndex, 0);
    expect(controller.trailingExpanded, isTrue);
    expect(
      controller.clusterPresentation,
      LiquidDockClusterPresentation.compact,
    );
    expect(find.text('H'), findsOneWidget);
    expect(find.text('Find something'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'harbor');
    expect(text.text, 'harbor');
    key.currentState!.dismiss();
    await tester.pumpAndSettle();
    expect(controller.trailingSelected, isFalse);
    expect(controller.selectedIndex, 0);
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('focused search can take the full row and then restore it', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: LiquidSearchPill(
            focusNode: focus,
            expandFullyOnFocus: true,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    focus.requestFocus();
    await tester.pump();
    expect(
      controller.clusterPresentation,
      LiquidDockClusterPresentation.hidden,
    );
    focus.unfocus();
    await tester.pumpAndSettle();
    expect(
      controller.trailingLayout,
      LiquidDockTrailingLayout.compactWhenSelected,
    );
    expect(
      controller.clusterPresentation,
      isNot(LiquidDockClusterPresentation.hidden),
    );
  });

  testWidgets('media play control toggles without a player', (tester) async {
    var playing = false;
    var bodyTaps = 0;
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          topAccessory: LiquidMediaPill(
            title: 'Evening session',
            subtitle: 'Placeholder track',
            playing: playing,
            onPlayPause: () => playing = !playing,
            onPressed: () => bodyTaps += 1,
          ),
        ),
      ),
    );
    expect(find.text('Placeholder track'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Play'));
    expect(playing, isTrue);
    await tester.tap(find.text('Evening session'));
    expect(bodyTaps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rtl search puts the field after the destination', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 360,
              child: LiquidDock(
                controller: controller,
                items: items,
                trailing: const LiquidSearchPill(hint: 'Find'),
              ),
            ),
          ),
        ),
      ),
    );
    controller.selectTrailing(expanded: true);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Find')).dx,
      lessThan(tester.getTopLeft(find.text('H')).dx),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('search clear glyph matches the leading icon inset', (
    tester,
  ) async {
    Future<void> expectBalanced({required bool rtl}) async {
      final controller = LiquidDockController(itemCount: 3);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 360,
                child: LiquidDock(
                  controller: controller,
                  items: items,
                  trailing: const LiquidSearchPill(hint: 'Find something'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Search'));
      await tester.pumpAndSettle();
      final empty = tester.getRect(
        find.byKey(const Key('liquid-dock-search-field')),
      );
      await tester.enterText(find.byType(EditableText), 'harbor');
      await tester.pump();
      final filled = tester.getRect(
        find.byKey(const Key('liquid-dock-search-field')),
      );
      expect(filled, empty);
      final search = tester.getRect(
        find.byKey(const Key('liquid-dock-search-glyph')),
      );
      final clear = tester.getRect(
        find.byKey(const Key('liquid-dock-search-clear-glyph')),
      );
      final leading = rtl
          ? filled.right - search.right
          : search.left - filled.left;
      final trailing = rtl
          ? clear.left - filled.left
          : filled.right - clear.right;
      expect(leading, closeTo(12, 0.5));
      expect(trailing, closeTo(leading, 0.5));
      final target = tester.getSize(find.bySemanticsLabel('Clear search'));
      expect(target.width, greaterThanOrEqualTo(44));
      expect(target.height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    }

    await expectBalanced(rtl: false);
    await expectBalanced(rtl: true);
  });

  testWidgets('search clear empties the field and keeps it open', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const LiquidSearchPill(hint: 'Find something'),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pump();
    final clear = tester.getSize(find.bySemanticsLabel('Clear search'));
    expect(clear.width, greaterThanOrEqualTo(44));
    expect(clear.height, greaterThanOrEqualTo(44));
    await tester.tap(find.bySemanticsLabel('Clear search'));
    await tester.pump();
    expect(find.text('harbor'), findsNothing);
    expect(find.text('Find something'), findsOneWidget);
    expect(controller.trailingExpanded, isTrue);
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search and a media pill survive minimize and reverse', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const LiquidSearchPill(),
          topAccessory: const LiquidMediaPill(
            title: 'Evening session',
            subtitle: 'Placeholder track',
          ),
        ),
      ),
    );
    controller.collapse();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.takeException(), isNull);
    controller.expand();
    await tester.pump(const Duration(milliseconds: 30));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text('Placeholder track'), findsOneWidget);
    expect(find.bySemanticsLabel('Search'), findsOneWidget);
  });

  testWidgets('a custom builder follows the presentation', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const Text('Go'),
          topAccessory: LiquidAccessoryPill(
            builder: (context, presentation) {
              return Text(presentation.betweenControls ? 'Between' : 'Above');
            },
          ),
        ),
      ),
    );
    expect(find.text('Above'), findsOneWidget);
    controller.collapse();
    await tester.pumpAndSettle();
    expect(find.text('Between'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress and large text do not overflow', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.4)),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 180,
              child: LiquidDock(
                controller: controller,
                items: items,
                topAccessory: const LiquidAccessoryPill(
                  title: 'North pier survey',
                  subtitle: 'In progress',
                  progress: 0.62,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('North pier survey'), findsOneWidget);
    controller.collapse();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('two actions leave the title visible while minimized', (
    tester,
  ) async {
    final controller = LiquidDockController(
      itemCount: 3,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const Text('Go'),
          topAccessory: LiquidAccessoryPill(
            title: 'North pier survey',
            subtitle: 'In progress',
            progress: 0.62,
            actions: const [Text('Pause'), Text('Open')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('North pier survey'), findsOneWidget);
    expect(
      tester.getSize(find.text('North pier survey')).width,
      greaterThan(40),
    );
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion still keeps the accessory readable', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 360,
              child: LiquidDock(
                controller: controller,
                items: items,
                topAccessory: const LiquidAccessoryPill(
                  title: 'Harbor Raid',
                  subtitle: '4 players · Round 3',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    controller.collapse();
    await tester.pump();
    expect(find.text('4 players · Round 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
