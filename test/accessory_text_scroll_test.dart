import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const longTitle =
      'Evening session from the north hall archive with extra words';
  const shortTitle = 'Notes';
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
    LiquidDockItem(label: 'Create', icon: Text('C')),
  ];

  Widget host(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    bool reduceMotion = false,
    double textScale = 1,
    Size size = const Size(360, 800),
    LiquidDockStyle style = LiquidDockStyle.glass,
  }) {
    return Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          disableAnimations: reduceMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: LiquidDockChrome(
          style: style,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(width: size.width, child: child),
          ),
        ),
      ),
    );
  }

  Future<void> pumpPill(
    WidgetTester tester,
    Widget pill, {
    TextDirection direction = TextDirection.ltr,
    bool reduceMotion = false,
    double textScale = 1,
    Size size = const Size(360, 800),
    LiquidDockStyle style = LiquidDockStyle.glass,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      host(
        pill,
        direction: direction,
        reduceMotion: reduceMotion,
        textScale: textScale,
        size: size,
        style: style,
      ),
    );
    await tester.pump();
  }

  double titleDx(WidgetTester tester, String title) {
    return tester.getTopLeft(find.text(title).first).dx;
  }

  testWidgets('default policy keeps ellipsis and does not animate', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(title: longTitle, subtitle: 'North hall'),
    );
    expect(find.text(longTitle), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('fitting text does not start a ticker', (tester) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: shortTitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(shortTitle), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('disabled overflowing text does not animate', (tester) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: longTitle,
        textScroll: LiquidAccessoryTextScroll(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text(longTitle), findsOneWidget);
  });

  testWidgets('overflowing title scrolls after the initial delay', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: longTitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          speed: 40,
          initialDelay: Duration(milliseconds: 200),
        ),
      ),
    );
    final start = titleDx(tester, longTitle);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, longTitle), lessThan(start));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('subtitle scrolling is independent of the title', (tester) async {
    const subtitle = 'North hall live recording from the archive desk';
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: shortTitle,
        subtitle: subtitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.disabled,
          subtitle: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          speed: 40,
        ),
      ),
    );
    expect(find.text(shortTitle), findsOneWidget);
    final start = titleDx(tester, subtitle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, subtitle), lessThan(start));
    expect(find.text(shortTitle), findsOneWidget);
  });

  Future<void> pumpMedia(WidgetTester tester, {required bool playing}) {
    return pumpPill(
      tester,
      LiquidMediaPill(
        title: longTitle,
        subtitle: 'North hall',
        playing: playing,
        onPlayPause: () {},
        textScroll: const LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenActive,
          initialDelay: Duration.zero,
          speed: 40,
        ),
      ),
    );
  }

  testWidgets('media scrolling follows playing, pause, and resume', (
    tester,
  ) async {
    await pumpMedia(tester, playing: false);
    expect(tester.hasRunningAnimations, isFalse);
    final paused = titleDx(tester, longTitle);

    await pumpMedia(tester, playing: true);
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, longTitle), lessThan(paused));

    await pumpMedia(tester, playing: false);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    final stopped = titleDx(tester, longTitle);
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, longTitle), stopped);

    await pumpMedia(tester, playing: true);
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, longTitle), lessThan(stopped));
  });

  testWidgets('tapping play and pause starts and stops media scrolling', (
    tester,
  ) async {
    var playing = false;
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            return LiquidMediaPill(
              title: longTitle,
              playing: playing,
              onPlayPause: () => setState(() => playing = !playing),
              textScroll: const LiquidAccessoryTextScroll(
                title: LiquidAccessoryTextScrollPolicy.whenActive,
                initialDelay: Duration.zero,
                speed: 40,
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    final paused = titleDx(tester, longTitle);
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, longTitle), lessThan(paused));

    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('changing the title resets the scroll', (tester) async {
    var title = longTitle;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            return GestureDetector(
              onTap: () => setState(() {
                title = 'Lantern hour from the east stair archive recording';
              }),
              child: LiquidAccessoryPill(
                title: title,
                textScroll: const LiquidAccessoryTextScroll(
                  title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
                  initialDelay: Duration.zero,
                  speed: 40,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(longTitle), findsWidgets);

    await tester.tap(find.byType(LiquidAccessoryPill));
    await tester.pump();
    const next = 'Lantern hour from the east stair archive recording';
    expect(find.text(next), findsWidgets);
    final reset = titleDx(tester, next);
    await tester.pump(const Duration(milliseconds: 50));
    expect(titleDx(tester, next), closeTo(reset, 2));
  });

  testWidgets('expanded and minimized accessories can scroll', (tester) async {
    final controller = LiquidDockController(itemCount: 3);
    addTearDown(controller.dispose);
    await pumpPill(
      tester,
      LiquidDock(
        controller: controller,
        items: items,
        trailing: const Text('Go'),
        topAccessory: const LiquidAccessoryPill(
          title: longTitle,
          textScroll: LiquidAccessoryTextScroll(
            title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
            initialDelay: Duration.zero,
            speed: 40,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(longTitle), findsWidgets);
    controller.collapse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(longTitle), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('plain and liquid pills both scroll overflowing titles', (
    tester,
  ) async {
    for (final style in [LiquidDockStyle.plain, LiquidDockStyle.glass]) {
      await pumpPill(
        tester,
        const LiquidAccessoryPill(
          title: longTitle,
          textScroll: LiquidAccessoryTextScroll(
            title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
            initialDelay: Duration.zero,
            speed: 40,
          ),
        ),
        style: style,
      );
      final start = titleDx(tester, longTitle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(titleDx(tester, longTitle), lessThan(start), reason: '$style');
    }
  });

  testWidgets('multiple actions stay tappable while the title scrolls', (
    tester,
  ) async {
    var body = 0;
    var first = 0;
    var second = 0;
    await pumpPill(
      tester,
      LiquidAccessoryPill(
        title: longTitle,
        onPressed: () => body += 1,
        textScroll: const LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
        ),
        accessoryActions: [
          LiquidAccessoryAction(
            icon: const Text('A'),
            label: 'First',
            onPressed: () => first += 1,
          ),
          LiquidAccessoryAction(
            icon: const Text('B'),
            label: 'Second',
            onPressed: () => second += 1,
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('liquid-dock-accessory-body')));
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is LiquidAccessoryActionButton &&
            widget.action.label == 'First',
      ),
    );
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is LiquidAccessoryActionButton &&
            widget.action.label == 'Second',
      ),
    );
    expect(body, 1);
    expect(first, 1);
    expect(second, 1);
  });

  testWidgets('rtl scrolling moves toward the start edge', (tester) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: longTitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          speed: 40,
        ),
      ),
      direction: TextDirection.rtl,
    );
    final start = titleDx(tester, longTitle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(titleDx(tester, longTitle), greaterThan(start));
  });

  testWidgets('large text still scrolls only when it overflows', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: 'Field notes from the west corridor',
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          speed: 40,
        ),
      ),
      textScale: 2,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Field notes from the west corridor'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps ellipsis and does not animate', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: longTitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
        ),
      ),
      reduceMotion: true,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(longTitle), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    final text = tester.widget<Text>(find.text(longTitle));
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('a width change recalculates overflow', (tester) async {
    const title = 'Harbor Raid across the western quay';
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: title,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
        ),
      ),
      size: const Size(720, 800),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(title), findsOneWidget);

    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: title,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          speed: 40,
        ),
      ),
      size: const Size(220, 800),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(title), findsWidgets);
  });

  testWidgets('semantics keep the complete title', (tester) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: longTitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
        ),
      ),
    );
    expect(find.bySemanticsLabel(longTitle), findsOneWidget);
  });

  testWidgets('standalone scrolling text keeps the complete title', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const SizedBox(
        width: 160,
        child: LiquidAccessoryScrollingText(
          text: longTitle,
          policy: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel(longTitle), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('standalone reduced motion follows MediaQuery', (tester) async {
    await pumpPill(
      tester,
      const SizedBox(
        width: 160,
        child: LiquidAccessoryScrollingText(
          text: longTitle,
          policy: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          style: TextStyle(fontSize: 14),
        ),
      ),
      reduceMotion: true,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(longTitle), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    expect(
      tester.widget<Text>(find.text(longTitle)).overflow,
      TextOverflow.ellipsis,
    );
  });

  testWidgets('standalone active-only scrolling waits for the caller', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const SizedBox(
        width: 160,
        child: LiquidAccessoryScrollingText(
          text: longTitle,
          policy: LiquidAccessoryTextScrollPolicy.whenActive,
          active: false,
          initialDelay: Duration.zero,
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);

    await pumpPill(
      tester,
      const SizedBox(
        width: 160,
        child: LiquidAccessoryScrollingText(
          text: longTitle,
          policy: LiquidAccessoryTextScrollPolicy.whenActive,
          active: true,
          initialDelay: Duration.zero,
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('disposing standalone scrolling text releases the ticker', (
    tester,
  ) async {
    await pumpPill(
      tester,
      const SizedBox(
        width: 160,
        child: LiquidAccessoryScrollingText(
          text: longTitle,
          policy: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposing the pill releases the ticker', (tester) async {
    await pumpPill(
      tester,
      const LiquidAccessoryPill(
        title: longTitle,
        textScroll: LiquidAccessoryTextScroll(
          title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
          initialDelay: Duration.zero,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });
}
