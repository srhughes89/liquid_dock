import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
  ];

  Widget host(
    Widget dock, {
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
    double width = 360,
    LiquidDockStyle style = LiquidDockStyle.glass,
  }) {
    return Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQueryData(
          size: Size(width + 40, 800),
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: width,
            child: LiquidDock(items: items, style: style, topAccessory: dock),
          ),
        ),
      ),
    );
  }

  Finder actionFinder(String label) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is LiquidAccessoryActionButton && widget.action.label == label,
    );
  }

  Rect actionRect(WidgetTester tester, String label) {
    return tester.getRect(actionFinder(label));
  }

  double gapBetween(WidgetTester tester, String start, String end) {
    final first = actionRect(tester, start);
    final second = actionRect(tester, end);
    if (first.center.dx <= second.center.dx) {
      return second.left - first.right;
    }
    return first.left - second.right;
  }

  LiquidMediaPill media({
    LiquidAccessoryStyle? style,
    List<LiquidAccessoryAction> extra = const [],
    VoidCallback? onBody,
    VoidCallback? onPlay,
  }) {
    return LiquidMediaPill(
      title: 'Evening session',
      subtitle: 'North hall',
      onPressed: onBody,
      onPlayPause: onPlay,
      placePrimaryLast: true,
      style: style,
      accessoryActions: extra,
    );
  }

  testWidgets('default action gaps keep the existing spacing', (tester) async {
    await tester.pumpWidget(
      host(
        media(
          extra: [
            LiquidAccessoryAction(
              icon: const Text('+'),
              label: 'Add',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    expect(gapBetween(tester, 'Add', 'Play'), closeTo(8, 0.5));
  });

  testWidgets('actionSpacing tightens every later action', (tester) async {
    var body = 0;
    var play = 0;
    var add = 0;
    var more = 0;
    await tester.pumpWidget(
      host(
        media(
          style: const LiquidAccessoryStyle(actionSpacing: 4),
          onBody: () => body++,
          onPlay: () => play++,
          extra: [
            LiquidAccessoryAction(
              icon: const Text('+'),
              label: 'Add',
              onPressed: () => add++,
            ),
            LiquidAccessoryAction(
              icon: const Text('*'),
              label: 'More',
              onPressed: () => more++,
            ),
          ],
        ),
      ),
    );

    expect(gapBetween(tester, 'Add', 'More'), closeTo(4, 0.5));
    expect(gapBetween(tester, 'More', 'Play'), closeTo(4, 0.5));
    expect(tester.getSize(actionFinder('Add')), const Size(48, 48));
    expect(tester.getSize(actionFinder('Play')), const Size(48, 48));
    expect(
      tester
          .widget<LiquidAccessoryActionButton>(
            find.ancestor(
              of: find.text('+'),
              matching: find.byType(LiquidAccessoryActionButton),
            ),
          )
          .action
          .iconSize,
      24,
    );

    await tester.tap(actionFinder('Add'));
    await tester.tap(actionFinder('More'));
    await tester.tap(actionFinder('Play'));
    await tester.tap(find.text('Evening session'));
    expect(add, 1);
    expect(more, 1);
    expect(play, 1);
    expect(body, 1);
  });

  testWidgets('a per-action spacing overrides the group gap', (tester) async {
    await tester.pumpWidget(
      host(
        media(
          style: const LiquidAccessoryStyle(actionSpacing: 4),
          extra: [
            LiquidAccessoryAction(
              icon: const Text('+'),
              label: 'Add',
              onPressed: () {},
            ),
            LiquidAccessoryAction(
              icon: const Text('*'),
              label: 'More',
              spacing: 2,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    expect(gapBetween(tester, 'Add', 'More'), closeTo(2, 0.5));
    expect(gapBetween(tester, 'More', 'Play'), closeTo(4, 0.5));
  });

  testWidgets('generic pills use the same action spacing', (tester) async {
    await tester.pumpWidget(
      host(
        LiquidAccessoryPill(
          title: 'Harbor',
          style: const LiquidAccessoryStyle(actionSpacing: 4),
          accessoryActions: [
            LiquidAccessoryAction(
              icon: const Text('A'),
              label: 'Alpha',
              onPressed: () {},
            ),
            LiquidAccessoryAction(
              icon: const Text('B'),
              label: 'Beta',
              onPressed: () {},
            ),
            LiquidAccessoryAction.primary(
              icon: const Text('C'),
              label: 'Gamma',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    expect(gapBetween(tester, 'Alpha', 'Beta'), closeTo(4, 0.5));
    expect(gapBetween(tester, 'Beta', 'Gamma'), closeTo(4, 0.5));
  });

  testWidgets('plain, RTL, narrow, and large text keep action spacing', (
    tester,
  ) async {
    Future<void> pumpCase({
      required LiquidDockStyle style,
      required TextDirection direction,
      required double width,
      required double textScale,
    }) async {
      await tester.pumpWidget(
        host(
          media(
            style: const LiquidAccessoryStyle(actionSpacing: 4),
            extra: [
              LiquidAccessoryAction(
                icon: const Text('+'),
                label: 'Add',
                onPressed: () {},
              ),
              LiquidAccessoryAction(
                icon: const Text('*'),
                label: 'More',
                onPressed: () {},
              ),
            ],
          ),
          style: style,
          direction: direction,
          width: width,
          textScale: textScale,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(actionFinder('Add'), findsOneWidget);
      expect(actionFinder('More'), findsOneWidget);
      expect(actionFinder('Play'), findsOneWidget);
      expect(gapBetween(tester, 'Add', 'More'), lessThanOrEqualTo(4.5));
      expect(gapBetween(tester, 'More', 'Play'), lessThanOrEqualTo(4.5));
      expect(tester.getSize(actionFinder('Add')).shortestSide, 48);
      expect(tester.getSize(actionFinder('Play')).shortestSide, 48);
    }

    await pumpCase(
      style: LiquidDockStyle.plain,
      direction: TextDirection.ltr,
      width: 360,
      textScale: 1,
    );
    await pumpCase(
      style: LiquidDockStyle.glass,
      direction: TextDirection.rtl,
      width: 360,
      textScale: 1,
    );
    await pumpCase(
      style: LiquidDockStyle.plain,
      direction: TextDirection.rtl,
      width: 280,
      textScale: 1.8,
    );
    await pumpCase(
      style: LiquidDockStyle.glass,
      direction: TextDirection.ltr,
      width: 280,
      textScale: 1.8,
    );
  });

  testWidgets('minimized media still hides secondary actions', (tester) async {
    final controller = LiquidDockController(
      itemCount: 2,
      initiallyCollapsed: true,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            disableAnimations: true,
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 360,
              child: LiquidDock(
                controller: controller,
                items: items,
                topAccessory: media(
                  style: const LiquidAccessoryStyle(actionSpacing: 4),
                  extra: [
                    LiquidAccessoryAction(
                      icon: const Text('+'),
                      label: 'Add',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(actionFinder('Add'), findsNothing);
    expect(actionFinder('Play'), findsOneWidget);
  });
}
