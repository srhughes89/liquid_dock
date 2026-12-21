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
/// Glass is the floating dock. Plain is a full-width traditional bar that does
/// not minimize. Both share the controller and the accessory slots. Switching
/// styles does not reset the selected destination or the minimization
/// preference.
library;

export 'src/liquid_dock.dart'
    show LiquidDock, LiquidDockPlainBuilder, LiquidDockPlainScope;
export 'src/rendering/dock_row.dart' show LiquidDockAccessory, LiquidDockSlot;
export 'src/accessories/liquid_accessory_progress.dart'
    show
        LiquidAccessoryProgress,
        LiquidAccessoryProgressKind,
        LiquidAccessoryProgressView;
export 'src/liquid_dock_unset.dart' show liquidDockUnset, liquidDockCopy;
export 'src/accessories/liquid_accessory_action.dart'
    show LiquidAccessoryAction, LiquidAccessoryActionButton;
export 'src/accessories/liquid_accessory_pill.dart'
    show
        LiquidAccessoryBuilder,
        LiquidAccessoryPill,
        LiquidAccessoryPresentation,
        LiquidAccessoryStyle;
export 'src/accessories/liquid_accessory_text_scroll.dart'
    show
        LiquidAccessoryScrollingText,
        LiquidAccessoryTextScroll,
        LiquidAccessoryTextScrollPolicy;
export 'src/accessories/liquid_artwork_style.dart' show LiquidArtworkStyle;
export 'src/accessories/liquid_media_pill.dart' show LiquidMediaPill;
export 'src/accessories/liquid_search_pill.dart'
    show LiquidSearchPill, LiquidSearchPillState;
export 'src/liquid_dock_chrome.dart';
export 'src/liquid_dock_configuration.dart';
export 'src/liquid_dock_controller.dart';
export 'src/liquid_dock_item.dart';
export 'src/liquid_dock_metrics.dart';
export 'src/liquid_dock_motion.dart';
export 'src/liquid_dock_theme.dart';
