import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const items = [
    LiquidDockItem(label: 'Home', icon: Text('H')),
    LiquidDockItem(label: 'Library', icon: Text('L')),
  ];

  test('label visibility grows the compact cluster instead of clipping', () {
    const theme = LiquidDockTheme.light();
    final hidden = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: LiquidDockClusterPresentation.compact,
      topAccessoryVisible: false,
      labelVisibility: LiquidDockLabelVisibility.iconsOnly,
    );
    final visible = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: LiquidDockClusterPresentation.compact,
      topAccessoryVisible: false,
      labelVisibility: LiquidDockLabelVisibility.always,
    );
    expect(visible.clusterExtent, greaterThan(hidden.clusterExtent));
  });

  test('defaults keep brand blue out of the selected color', () {
    expect(
      const LiquidDockTheme.dark().selectedColor,
      isNot(const Color(0xFF187DBF)),
    );
    expect(
      const LiquidDockTheme.referenceDark().selectedColor,
      const Color(0xFF187DBF),
    );
    expect(
      const LiquidDockTheme.dark().resolvedIndicatorColor,
      isNot(const LiquidDockTheme.dark().selectedColor),
    );
  });

  test('theme overrides keep the indicator and blur tokens', () {
    final overridden = const LiquidDockTheme.light().copyWith(
      indicatorColor: Color(0xFF00AA44),
      blurSigma: 12,
      radius: 20,
      opaque: true,
    );
    expect(overridden.resolvedIndicatorColor, const Color(0xFF00AA44));
    expect(overridden.blurSigma, 12);
    expect(overridden.radius, 20);
    expect(overridden.opaque, isTrue);
  });

  testWidgets('a zero blur sigma skips the backdrop filter', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 320,
            child: LiquidDock(
              items: items,
              theme: const LiquidDockTheme.dark().copyWith(blurSigma: 0),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(BackdropFilter), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
