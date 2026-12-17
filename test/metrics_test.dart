import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const theme = LiquidDockTheme.light();

  LiquidDockMetrics metrics({
    LiquidDockClusterPresentation presentation =
        LiquidDockClusterPresentation.expanded,
    bool topAccessory = false,
    double safeInset = 0,
    LiquidDockClearance clearance = LiquidDockClearance.reportSafeInset,
    TextScaler textScaler = TextScaler.noScaling,
    double keyboardInset = 0,
  }) {
    return LiquidDockMetrics.resolve(
      theme: theme,
      presentation: presentation,
      topAccessoryVisible: topAccessory,
      bottomSafeInset: safeInset,
      clearance: clearance,
      textScaler: textScaler,
      keyboardInset: keyboardInset,
    );
  }

  test('glass and the metrics formula ignore keyboard inset', () {
    final withKeyboard = metrics(keyboardInset: 300);
    final withoutKeyboard = metrics();
    expect(withKeyboard.extent, withoutKeyboard.extent);
    expect(withKeyboard.contentClearance, withoutKeyboard.contentClearance);
  });

  test('top accessory and collapse change extent', () {
    final expanded = metrics();
    final withAccessory = metrics(topAccessory: true);
    final compact = metrics(
      presentation: LiquidDockClusterPresentation.compact,
    );
    expect(withAccessory.extent, greaterThan(expanded.extent));
    expect(compact.clusterExtent, lessThan(expanded.clusterExtent));
    expect(compact.extent, lessThan(expanded.extent));
  });

  test('large text grows the expanded cluster and keeps a touch target', () {
    final normal = metrics();
    final large = metrics(textScaler: const TextScaler.linear(2));
    expect(large.scaledLabelSize, theme.labelFontSize * 2);
    expect(large.labelLines, 2);
    expect(large.clusterExtent, greaterThan(normal.clusterExtent));
    expect(large.clusterExtent, greaterThanOrEqualTo(theme.minTouchTarget));
  });

  test('clearance modes split the safe inset', () {
    final reported = metrics(safeInset: 34);
    final included = metrics(
      safeInset: 34,
      clearance: LiquidDockClearance.includeSafeInset,
    );
    expect(reported.safeInsetInBox, 0);
    expect(reported.safeInsetInClearance, 34);
    expect(reported.contentClearance, reported.extent + 34);
    expect(included.safeInsetInBox, 34);
    expect(included.contentClearance, included.extent);
    expect(included.extent, reported.extent + 34);
  });

  test('plain and glass share the same metrics inputs', () {
    final resolved = metrics(topAccessory: true, safeInset: 12);
    expect(resolved.extent, greaterThan(0));
    expect(LiquidDockStyle.values, hasLength(2));
  });
}
