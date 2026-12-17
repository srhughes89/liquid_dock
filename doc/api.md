# Public API contract

This contract is the foundation freeze for 0.0.1. Renderer details can change in a later minor version. The selection and ownership rules below are stable unless a major version says otherwise.

## Items

```dart
const LiquidDockItem(
  label: 'Home',
  icon: Text('H'),
  selectedIcon: Text('H'),
  semanticLabel: 'Home',
);
```

`semanticsLabel` is `semanticLabel` when set, otherwise `label`.

## Controller

```dart
final controller = LiquidDockController(
  itemCount: 3,
  minimize: LiquidDockMinimize.onScrollDown,
  trailingLayout: LiquidDockTrailingLayout.compactWhenSelected,
);

controller.selectItem(1);
controller.selectTrailing(expanded: true);
controller.setTrailingExpanded(false);
controller.clearTrailing();
controller.handleScroll(delta: 12, offset: 40);
controller.collapse();
controller.expand();
controller.setMinimize(LiquidDockMinimize.disabled);
```

`LiquidDockSelection` carries `index`, `trailingSelected`, `trailingExpanded`, and `scrollCollapsed`.

`clusterPresentation` is `expanded`, `compact`, or `hidden`. Hidden means the trailing content is expanded. Compact means the trailing slot is selected and the layout policy says to compact. Scroll collapse does not change this value.

## Scroll

Defaults: collapse when `delta > 4` and `offset > 0`; ignore `delta.abs() >= 120`; expand only when collapsed and `offset <= 0`. Upward movement in the middle of a list does not expand.

A selection locks scroll minimization for 1200 ms. `expand()` locks it for 800 ms. Tests inject the clock.

`handleScroll` after `dispose` does nothing. Other methods throw `StateError` after disposal.

## Widget

```dart
LiquidDock(
  controller: controller,
  style: LiquidDockStyle.glass,
  minimize: LiquidDockMinimize.onScrollDown,
  items: items,
  top: const SizedBox(height: 28),
  trailing: const Text('Action'),
  onTrailingPressed: () {},
  plainBuilder: (context, scope) => Text(scope.items[scope.selectedIndex].label),
  onMetrics: (metrics) {},
)
```

A null `controller` is created and disposed by the widget. A supplied controller is not disposed by the widget. Replacing it detaches the old controller. Attaching one controller to two docks throws.

A null `minimize` does not overwrite the controller after the first build. A later non-null change writes through.

## Theme

`LiquidDockTheme.dark`, `.light`, `.opaqueDark`, and `.opaqueLight`. `LiquidDockTheme.forBrightness` returns the matching translucent preset. This is not a Material `ThemeExtension`.

## Metrics

```dart
final metrics = LiquidDockMetrics.resolve(
  theme: LiquidDockTheme.light,
  presentation: controller.clusterPresentation,
  topAccessoryVisible: true,
  bottomSafeInset: MediaQuery.paddingOf(context).bottom,
  textScaler: MediaQuery.textScalerOf(context),
  labelVisibility: LiquidDockLabelVisibility.whenExpanded,
);
```

`metrics.extent` is the settled box height. `metrics.contentClearance` is the space the body should keep free. During an animation the painted height moves toward that extent.

`onMetrics` reports that clearance after layout. Pad important content by it. Decorative content can keep drawing under the dock so the glass has a background to sample. The example paints its colored panels edge to edge and insets only the label list.

## Rendering

`LiquidDockLabelVisibility.whenExpanded` paints labels only while the cluster is expanded. `always` reserves label space in the compact cluster so the text is not clipped. `iconsOnly` hides the visual label and keeps the semantic label.

Changing `style` does not reset `selectedIndex` or `scrollCollapsed`. Collapse, expand, and trailing width animate unless reduced motion is on, in which case the duration is zero.

`LiquidDockMinimize.disabled` ignores scroll. `collapse()` can still collapse the dock, and later scroll events do not expand that collapse.

Public presets use a neutral selected color. Pass `selectedColor` to match a product palette. `opaque`, or a blur sigma of zero, paints a solid fill and skips the backdrop filter. Plain rendering always skips the filter and paints `fillColor` at full opacity.
