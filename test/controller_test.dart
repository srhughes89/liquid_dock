import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  LiquidDockController controller({DateTime Function()? clock}) {
    return LiquidDockController(itemCount: 3, clock: clock);
  }

  test('scroll down collapses and returning to the start expands', () {
    final dock = controller();
    dock.handleScroll(30, 5);
    expect(dock.scrollCollapsed, isTrue);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.compact);
    dock.handleScroll(0, -5);
    expect(dock.scrollCollapsed, isFalse);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.expanded);
    dock.dispose();
  });

  test('a delta of 4 does not collapse and a fling is ignored', () {
    final dock = controller();
    dock.handleScroll(40, 4);
    expect(dock.scrollCollapsed, isFalse);
    dock.handleScroll(80, 120);
    expect(dock.scrollCollapsed, isFalse);
    dock.dispose();
  });

  test('an upward scroll away from the start expands', () {
    final dock = controller();
    dock.handleScroll(80, 10);
    expect(dock.scrollCollapsed, isTrue);
    dock.handleScroll(40, -30);
    expect(dock.scrollCollapsed, isFalse);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.expanded);
    dock.dispose();
  });

  test(
    'upward jitter does not expand and downward jitter does not collapse',
    () {
      final dock = controller();
      dock.handleScroll(80, 10);
      expect(dock.scrollCollapsed, isTrue);
      dock.handleScroll(76, -4);
      expect(dock.scrollCollapsed, isTrue);
      dock.handleScroll(40, -5);
      expect(dock.scrollCollapsed, isFalse);
      dock.handleScroll(44, 4);
      expect(dock.scrollCollapsed, isFalse);
      dock.dispose();
    },
  );

  test('disabled minimization ignores scroll and clears collapse', () {
    final dock = controller();
    dock.handleScroll(40, 10);
    dock.setMinimize(LiquidDockMinimize.disabled);
    expect(dock.scrollCollapsed, isFalse);
    dock.handleScroll(80, 20);
    expect(dock.scrollCollapsed, isFalse);
    dock.collapse();
    expect(dock.scrollCollapsed, isTrue);
    dock.handleScroll(0, -10);
    expect(dock.scrollCollapsed, isTrue);
    dock.expand();
    expect(dock.scrollCollapsed, isFalse);
    dock.dispose();
  });

  test('selection lock ignores scroll until the clock passes it', () {
    var now = DateTime(2026);
    final dock = controller(clock: () => now);
    dock.selectItem(1);
    dock.handleScroll(50, 10);
    expect(dock.scrollCollapsed, isFalse);
    now = now.add(const Duration(milliseconds: 1200));
    dock.handleScroll(50, 10);
    expect(dock.scrollCollapsed, isTrue);
    dock.dispose();
  });

  test('trailing selection keeps the destination index', () {
    final dock = controller();
    dock.selectItem(2);
    dock.selectTrailing();
    expect(dock.selectedIndex, 2);
    expect(dock.trailingSelected, isTrue);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.compact);
    dock.setTrailingExpanded(true);
    expect(dock.scrollCollapsed, isFalse);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.compact);
    dock.clearTrailing();
    expect(dock.selectedIndex, 2);
    expect(dock.trailingSelected, isFalse);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.expanded);
    dock.dispose();
  });

  test('unchanged trailing layout does not compact the cluster', () {
    final dock = controller();
    dock.setTrailingLayout(LiquidDockTrailingLayout.unchanged);
    dock.selectTrailing();
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.expanded);
    dock.setTrailingExpanded(true);
    expect(dock.clusterPresentation, LiquidDockClusterPresentation.hidden);
    dock.dispose();
  });

  test(
    'scroll collapse stays independent while a trailing accessory is selected',
    () {
      final dock = controller();
      dock.selectTrailing();
      var now = DateTime(2026);
      // Replace clock by constructing with a clock. The selection above used
      // the real clock, so build a fresh controller for the timed sample.
      dock.dispose();
      now = DateTime(2026);
      final timed = LiquidDockController(itemCount: 3, clock: () => now);
      timed.selectItem(1);
      now = now.add(const Duration(seconds: 2));
      timed.selectTrailing();
      now = now.add(const Duration(seconds: 2));
      timed.handleScroll(40, 10);
      expect(timed.trailingSelected, isTrue);
      expect(timed.scrollCollapsed, isTrue);
      expect(timed.selectedIndex, 1);
      timed.dispose();
    },
  );

  test('two controllers do not share scroll or selection', () {
    final first = controller();
    final second = controller();
    first.selectItem(1);
    first.handleScroll(20, 8);
    expect(second.selectedIndex, 0);
    expect(second.scrollCollapsed, isFalse);
    second.selectTrailing(expanded: true);
    expect(first.trailingSelected, isFalse);
    first.dispose();
    second.dispose();
  });

  test('scroll after dispose is ignored and mutation throws', () {
    final dock = controller();
    dock.dispose();
    expect(dock.isDisposed, isTrue);
    expect(() => dock.handleScroll(10, 10), returnsNormally);
    expect(() => dock.selectItem(1), throwsStateError);
  });

  test('a second attachment throws', () {
    final dock = controller();
    dock.attach();
    expect(dock.attach, throwsStateError);
    dock.detach();
    dock.attach();
    dock.detach();
    dock.dispose();
  });

  test('item count clamps the selected destination', () {
    final dock = LiquidDockController(itemCount: 4, initialIndex: 3);
    dock.bindItemCount(3);
    expect(dock.selectedIndex, 2);
    expect(() => dock.bindItemCount(6), throwsArgumentError);
    dock.dispose();
  });
}
