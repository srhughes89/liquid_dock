import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

import 'package:liquid_dock/src/accessories/accessory_glyphs.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
  ];

  Widget host(
    Widget dock, {
    double keyboard = 0,
    bool reduceMotion = false,
    Brightness brightness = Brightness.dark,
  }) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          disableAnimations: reduceMotion,
          platformBrightness: brightness,
          viewInsets: EdgeInsets.only(bottom: keyboard),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 360, child: dock),
        ),
      ),
    );
  }

  testWidgets('horizontal progress stays visible and does not tap the body', (
    tester,
  ) async {
    var body = 0;
    var progress = 0;
    await tester.pumpWidget(
      host(
        LiquidDock(
          items: items,
          topAccessory: LiquidAccessoryPill(
            title: 'Survey',
            onPressed: () => body += 1,
            progressIndicator: LiquidAccessoryProgress(
              value: 0.62,
              onPressed: () => progress += 1,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.getSize(find.byKey(const Key('liquid-dock-progress')));
    expect(bar.height, greaterThanOrEqualTo(4));
    expect(bar.width, greaterThan(40));
    expect(
      tester.getSemantics(find.byKey(const Key('liquid-dock-progress'))).value,
      '62 percent',
    );
    await tester.tap(find.byKey(const Key('liquid-dock-progress')));
    await tester.pump();
    expect(progress, 1);
    expect(body, 0);
  });

  testWidgets('circular progress shows center text and follows the value', (
    tester,
  ) async {
    var value = 0.4;
    late StateSetter update;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return LiquidDock(
              items: items,
              topAccessory: LiquidAccessoryPill(
                title: 'Survey',
                progressIndicator: LiquidAccessoryProgress(
                  value: value,
                  label: '4/12',
                  kind: LiquidAccessoryProgressKind.circular,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4/12'), findsOneWidget);
    expect(find.text('Survey'), findsOneWidget);
    update(() => value = 0.8);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final semantics = tester.getSemantics(
      find.byKey(const Key('liquid-dock-progress')),
    );
    expect(semantics.value, '80 percent');
    expect(semantics.label, 'Progress 4/12');
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow and minimized progress does not overflow', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 2);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            textScaler: TextScaler.linear(2.4),
          ),
          child: LiquidDock(
            controller: controller,
            items: items,
            trailing: const Text('Go'),
            topAccessory: LiquidAccessoryPill(
              title: 'Survey',
              subtitle: 'Running',
              progressIndicator: const LiquidAccessoryProgress(
                value: 0.62,
                label: '62%',
                kind: LiquidAccessoryProgressKind.circular,
              ),
              accessoryActions: [
                LiquidAccessoryAction.primary(
                  icon: const Text('P'),
                  label: 'Pause',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    controller.collapse();
    await tester.pumpAndSettle();
    expect(find.text('62%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a custom accessory reads the slot and keeps its state', (
    tester,
  ) async {
    final controller = LiquidDockController(itemCount: 2);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        LiquidDock(
          controller: controller,
          items: items,
          trailing: const Text('Go'),
          topAccessory: const _RememberingAccessory(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('expanded'), findsOneWidget);
    await tester.tap(find.textContaining('Count 0'));
    await tester.pump();
    expect(find.textContaining('Count 1'), findsOneWidget);
    controller.collapse();
    await tester.pumpAndSettle();
    expect(find.textContaining('minimized'), findsOneWidget);
    expect(find.textContaining('Count 1'), findsOneWidget);
    final slot = LiquidDockSlot.maybeOf(
      tester.element(find.textContaining('minimized')),
    );
    expect(slot?.minimized, isTrue);
    expect(slot?.maxWidth, greaterThan(0));
    expect(slot?.theme, isNotNull);
  });

  testWidgets('useDockSurface false skips the dock plate', (tester) async {
    await tester.pumpWidget(
      host(
        const LiquidDock(
          items: items,
          topAccessory: LiquidDockAccessory(
            useDockSurface: false,
            child: Text('Own surface'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Own surface'), findsOneWidget);
    expect(find.byKey(const Key('liquid-dock-accessory-plate')), findsNothing);
  });

  testWidgets('the dock plates a custom accessory that asks for a surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const LiquidDock(
          items: items,
          topAccessory: LiquidDockAccessory(child: Text('Plated')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('liquid-dock-accessory-plate')),
      findsOneWidget,
    );
  });

  testWidgets('dismiss glyph uses the content color in dark and light', (
    tester,
  ) async {
    Future<void> open(Brightness brightness, Color? override) async {
      final controller = LiquidDockController(itemCount: 2);
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      Widget dock({required double keyboard}) {
        return host(
          LiquidDock(
            controller: controller,
            theme: brightness == Brightness.dark
                ? const LiquidDockTheme.dark()
                : const LiquidDockTheme.light(),
            keyboardDismissColor: override,
            items: items,
            trailing: LiquidSearchPill(focusNode: focus, hint: 'Find'),
          ),
          keyboard: keyboard,
          brightness: brightness,
          reduceMotion: true,
        );
      }

      await tester.pumpWidget(dock(keyboard: 0));
      await tester.tap(find.bySemanticsLabel('Search'));
      await tester.pump();
      await tester.pumpWidget(dock(keyboard: 320));
      await tester.pump();
    }

    await open(Brightness.dark, null);
    expect(
      tester
          .widget<AccessoryGlyph>(
            find.descendant(
              of: find.bySemanticsLabel('Dismiss keyboard'),
              matching: find.byType(AccessoryGlyph),
            ),
          )
          .color,
      const LiquidDockTheme.dark().labelColor,
    );
    await open(Brightness.light, null);
    expect(
      tester
          .widget<AccessoryGlyph>(
            find.descendant(
              of: find.bySemanticsLabel('Dismiss keyboard'),
              matching: find.byType(AccessoryGlyph),
            ),
          )
          .color,
      const LiquidDockTheme.light().labelColor,
    );
    await open(Brightness.dark, const Color(0xFF123456));
    expect(
      tester
          .widget<AccessoryGlyph>(
            find.descendant(
              of: find.bySemanticsLabel('Dismiss keyboard'),
              matching: find.byType(AccessoryGlyph),
            ),
          )
          .color,
      const Color(0xFF123456),
    );
  });

  test('copyWith clears one nullable field and keeps the rest', () {
    const style = LiquidAccessoryStyle(
      fillColor: Color(0xFF112233),
      titleColor: Color(0xFFFFFFFF),
      actionSpacing: 4,
    );
    final cleared = style.copyWith(fillColor: null);
    expect(cleared.fillColor, isNull);
    expect(cleared.titleColor, const Color(0xFFFFFFFF));
    expect(cleared.actionSpacing, 4);
    expect(style.copyWith().fillColor, const Color(0xFF112233));
    expect(style.copyWith(actionSpacing: null).actionSpacing, isNull);

    final theme = const LiquidDockTheme.dark().copyWith(
      maxWidth: 240.0,
      indicatorColor: Color(0xFFABCDEF),
    );
    final reset = theme.copyWith(maxWidth: null);
    expect(reset.maxWidth, isNull);
    expect(reset.indicatorColor, const Color(0xFFABCDEF));
    expect(theme.copyWith().maxWidth, 240);
  });
}

class _RememberingAccessory extends StatefulWidget {
  const _RememberingAccessory();

  @override
  State<_RememberingAccessory> createState() => _RememberingAccessoryState();
}

class _RememberingAccessoryState extends State<_RememberingAccessory> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final slot = LiquidDockSlot.maybeOf(context);
    final minimized = slot?.minimized ?? false;
    return LiquidDockAccessory(
      child: GestureDetector(
        onTap: () => setState(() => _count += 1),
        child: Text('${minimized ? 'minimized' : 'expanded'} Count $_count'),
      ),
    );
  }
}
