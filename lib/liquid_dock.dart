/// A bottom dock with scroll minimization and two accessory slots.
///
/// Liquid Dock does not choose routes, store settings, or own playback.
/// Give it destinations and a [LiquidDockController]. Put any trailing widget
/// and any top accessory in the corresponding slots.
///
/// ```dart
/// final controller = LiquidDockController(itemCount: 3);
///
/// LiquidDock(
///   controller: controller,
///   items: const [
///     LiquidDockItem(label: 'Home', icon: Text('H')),
///     LiquidDockItem(label: 'Library', icon: Text('L')),
///     LiquidDockItem(label: 'Create', icon: Text('C')),
///   ],
///   trailing: Builder(
///     builder: (context) {
///       return GestureDetector(
///         onTap: () => LiquidDock.of(context).selectTrailing(),
///         child: const Text('Search'),
///       );
///     },
///   ),
/// )
/// ```
///
/// This version paints a solid foundation surface. The glass and plain
/// renderers are a later milestone and will use [LiquidDockMetrics].
library;

export 'src/liquid_dock.dart'
    show LiquidDock, LiquidDockPlainBuilder, LiquidDockPlainScope;
export 'src/liquid_dock_configuration.dart';
export 'src/liquid_dock_controller.dart';
export 'src/liquid_dock_item.dart';
export 'src/liquid_dock_metrics.dart';
export 'src/liquid_dock_motion.dart';
export 'src/liquid_dock_theme.dart';
