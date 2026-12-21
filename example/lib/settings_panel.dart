// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

import 'experiences.dart';

/// Values and actions for the playground settings panel.
class PlaygroundSettings {
  /// Creates the current settings snapshot.
  const PlaygroundSettings({
    required this.plain,
    required this.dark,
    required this.opaque,
    required this.minimize,
    required this.align,
    required this.showIndicator,
    required this.top,
    required this.trailing,
    required this.search,
    required this.searchTrails,
    required this.autofocusSearch,
    required this.hideAccessory,
    required this.hidePrevious,
    required this.hidePlainNavigation,
    required this.artwork,
    required this.addAction,
    required this.rewindAction,
    required this.tightCorners,
    required this.largeActions,
    required this.horizontalProgress,
    required this.severalMissions,
    required this.titleScroll,
    required this.subtitleScroll,
    required this.scrollSpeed,
    required this.scrollInitialDelayMs,
    required this.scrollRepeatDelayMs,
    required this.cartOwnsSurface,
    required this.customDismiss,
    required this.customTrailing,
    required this.accessory,
    required this.accessoryLabel,
    required this.lab,
    required this.count,
    required this.maxWidth,
    required this.blur,
    required this.radius,
    required this.indicatorMs,
    required this.opacity,
    required this.compactGap,
    required this.minimizeMs,
    required this.onStyle,
    required this.onDark,
    required this.onOpaque,
    required this.onMinimize,
    required this.onAlign,
    required this.onIndicator,
    required this.onTop,
    required this.onTrailing,
    required this.onSearch,
    required this.onSearchPlacement,
    required this.onAutofocus,
    required this.onHideAccessory,
    required this.onHidePrevious,
    required this.onHidePlainNavigation,
    required this.onArtwork,
    required this.onAdd,
    required this.onRewind,
    required this.onTightCorners,
    required this.onLargeActions,
    required this.onHorizontalProgress,
    required this.onSeveralMissions,
    required this.onTitleScroll,
    required this.onSubtitleScroll,
    required this.onScrollSpeed,
    required this.onScrollInitialDelayMs,
    required this.onScrollRepeatDelayMs,
    required this.onCartSurface,
    required this.onCustomDismiss,
    required this.onCustomTrailing,
    required this.onAccessory,
    required this.onCount,
    required this.onWidth,
    required this.onBlur,
    required this.onRadius,
    required this.onIndicatorMs,
    required this.onOpacity,
    required this.onGap,
    required this.onMinimizeMs,
    required this.onReset,
    required this.onBuildInfo,
    required this.onClose,
  });

  /// Whether Plain navigation is selected.
  final bool plain;

  /// Whether the dark playground theme is selected.
  final bool dark;

  /// Whether the dock skips blur.
  final bool opaque;

  /// Scroll minimization preference.
  final LiquidDockMinimize minimize;

  /// 0 left, 1 center, 2 right.
  final int align;

  /// Whether a minimized destination draws its indicator.
  final bool showIndicator;

  /// Whether the top accessory is present.
  final bool top;

  /// Whether the trailing slot is present.
  final bool trailing;

  /// Whether Search is available.
  final bool search;

  /// Whether Liquid keeps Search in the trailing slot.
  final bool searchTrails;

  /// Whether Search focuses as soon as it is selected.
  final bool autofocusSearch;

  /// Whether the keyboard hides the top accessory.
  final bool hideAccessory;

  /// Whether Liquid hides the previous destination while Search is focused.
  final bool hidePrevious;

  /// Whether Plain navigation hides while the keyboard is open.
  final bool hidePlainNavigation;

  /// Whether Plain accessories use artwork colors.
  final bool artwork;

  /// Whether the media add action is shown.
  final bool addAction;

  /// Whether the media rewind action is shown.
  final bool rewindAction;

  /// Whether Plain artwork uses a tighter top radius.
  final bool tightCorners;

  /// Whether accessory actions use a larger target.
  final bool largeActions;

  /// Whether the mission accessory uses a bar instead of a ring.
  final bool horizontalProgress;

  /// Whether the mission accessory summarizes several missions.
  final bool severalMissions;

  /// Title scrolling policy for the current accessory.
  final LiquidAccessoryTextScrollPolicy titleScroll;

  /// Subtitle scrolling policy for the current accessory.
  final LiquidAccessoryTextScrollPolicy subtitleScroll;

  /// Marquee speed in logical pixels per second.
  final double scrollSpeed;

  /// Delay before the first scroll, in milliseconds.
  final double scrollInitialDelayMs;

  /// Delay between scroll cycles, in milliseconds.
  final double scrollRepeatDelayMs;

  /// Whether the cart paints its own background.
  final bool cartOwnsSurface;

  /// Whether the keyboard dismiss control uses a custom icon.
  final bool customDismiss;

  /// Whether the trailing slot shows the custom widget instead of Search.
  final bool customTrailing;

  /// Selected accessory demonstration.
  final AccessoryKind accessory;

  /// Label for an accessory kind.
  final String Function(AccessoryKind kind) accessoryLabel;

  /// Whether Lab is the current demonstration.
  final bool lab;

  /// Number of Lab destinations, from 2 to 5.
  final int count;

  /// Liquid width. Zero means the theme default.
  final double maxWidth;

  /// Backdrop blur in logical pixels.
  final double blur;

  /// Corner radius in logical pixels.
  final double radius;

  /// Selection-indicator duration in milliseconds.
  final double indicatorMs;

  /// Glass opacity. Zero means the theme default.
  final double opacity;

  /// Gap beside a minimized accessory, in logical pixels.
  final double compactGap;

  /// Minimize animation duration in milliseconds.
  final double minimizeMs;

  /// Selects Liquid or Plain.
  final ValueChanged<bool> onStyle;

  /// Toggles the dark theme.
  final VoidCallback onDark;

  /// Toggles the opaque surface.
  final VoidCallback onOpaque;

  /// Toggles scroll minimization. Null while Plain is selected.
  final VoidCallback? onMinimize;

  /// Selects alignment. Null while Plain is selected.
  final ValueChanged<int>? onAlign;

  /// Toggles the minimized indicator. Null while Plain is selected.
  final VoidCallback? onIndicator;

  /// Toggles the top accessory.
  final VoidCallback onTop;

  /// Toggles the trailing slot.
  final VoidCallback onTrailing;

  /// Toggles Search.
  final VoidCallback onSearch;

  /// True places Search in the trailing slot. Null while Plain is selected.
  final ValueChanged<bool>? onSearchPlacement;

  /// Toggles immediate Search focus.
  final VoidCallback onAutofocus;

  /// Toggles hiding the accessory while the keyboard is open.
  final VoidCallback onHideAccessory;

  /// Toggles hiding the previous Liquid destination.
  final VoidCallback onHidePrevious;

  /// Toggles hiding Plain navigation while the keyboard is open.
  final VoidCallback onHidePlainNavigation;

  /// Toggles artwork colors. Null outside Plain.
  final VoidCallback? onArtwork;

  /// Toggles the add action.
  final VoidCallback onAdd;

  /// Toggles the rewind action.
  final VoidCallback onRewind;

  /// Toggles the tighter Plain radius. Null outside Plain.
  final VoidCallback? onTightCorners;

  /// Toggles larger action targets.
  final VoidCallback onLargeActions;

  /// Toggles the horizontal mission bar.
  final VoidCallback onHorizontalProgress;

  /// Toggles the multi-mission summary.
  final VoidCallback onSeveralMissions;

  /// Selects the title scrolling policy.
  final ValueChanged<LiquidAccessoryTextScrollPolicy> onTitleScroll;

  /// Selects the subtitle scrolling policy.
  final ValueChanged<LiquidAccessoryTextScrollPolicy> onSubtitleScroll;

  /// Changes marquee speed.
  final ValueChanged<double> onScrollSpeed;

  /// Changes the delay before the first scroll.
  final ValueChanged<double> onScrollInitialDelayMs;

  /// Changes the delay between scroll cycles.
  final ValueChanged<double> onScrollRepeatDelayMs;

  /// Toggles the cart's own background.
  final VoidCallback onCartSurface;

  /// Toggles the custom dismiss icon. Null while Plain is selected.
  final VoidCallback? onCustomDismiss;

  /// Toggles the custom trailing widget.
  final VoidCallback onCustomTrailing;

  /// Selects an accessory demonstration.
  final ValueChanged<AccessoryKind> onAccessory;

  /// Changes the Lab destination count. Null outside Lab.
  final ValueChanged<double>? onCount;

  /// Changes Liquid width. Null while Plain is selected.
  final ValueChanged<double>? onWidth;

  /// Changes blur. Null while Plain is selected.
  final ValueChanged<double>? onBlur;

  /// Changes the corner radius.
  final ValueChanged<double> onRadius;

  /// Changes the indicator duration.
  final ValueChanged<double> onIndicatorMs;

  /// Changes glass opacity. Null while Plain is selected.
  final ValueChanged<double>? onOpacity;

  /// Changes the minimized accessory gap.
  final ValueChanged<double> onGap;

  /// Changes the minimize duration.
  final ValueChanged<double> onMinimizeMs;

  /// Restores the agreed defaults.
  final VoidCallback onReset;

  /// Opens the build information screen.
  final VoidCallback onBuildInfo;

  /// Closes the panel.
  final VoidCallback onClose;
}

/// The settings panel. Descriptions stay in the playground, not the package.
class SettingsPanel extends StatelessWidget {
  /// Creates the panel.
  const SettingsPanel({super.key, required this.settings});

  /// Current values and actions.
  final PlaygroundSettings settings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = settings;
    const plainNote =
        'Unavailable while Plain is selected. The preference is kept.';
    final labNote = data.lab
        ? null
        : 'Lab only. Switch to Lab to change this. It has no effect here.';
    return Material(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close settings',
                  onPressed: data.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  'Changes apply immediately. These controls demonstrate the library. They are not a second navigation API.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: data.onReset,
                    child: const Text('Reset to defaults'),
                  ),
                ),
                const _Heading('Appearance'),
                const _Note(
                  'Choose the navigation family and the surface. Liquid floats and can blur. Plain is a full-width bar.',
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Liquid'),
                      selected: !data.plain,
                      onSelected: (_) => data.onStyle(false),
                    ),
                    ChoiceChip(
                      label: const Text('Plain'),
                      selected: data.plain,
                      onSelected: (_) => data.onStyle(true),
                    ),
                  ],
                ),
                const _Note(
                  'Liquid is the floating dock. Plain is the traditional bar and does not minimize.',
                ),
                _switch(
                  context,
                  label: 'Dark theme',
                  description: 'Switches the playground and the dock between light and dark surfaces.',
                  value: data.dark,
                  onChanged: (_) => data.onDark(),
                ),
                _switch(
                  context,
                  label: 'Opaque',
                  description: 'Skips backdrop blur and paints a solid dock. Useful where blur is unavailable.',
                  value: data.opaque,
                  onChanged: (_) => data.onOpaque(),
                ),
                const _Heading('Navigation'),
                const _Note(
                  'Minimization, alignment, width, and the minimized indicator apply to Liquid. Plain keeps the choices for when you switch back.',
                ),
                _switch(
                  context,
                  label: 'Minimize while scrolling',
                  description: data.plain
                      ? 'Plain does not minimize. $plainNote'
                      : 'Scrolling the page down collapses Liquid. Scrolling up expands it.',
                  value: data.minimize == LiquidDockMinimize.onScrollDown,
                  onChanged: data.onMinimize == null
                      ? null
                      : (_) => data.onMinimize!(),
                ),
                const _Note('Where the floating dock sits.'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in const [
                      (0, 'Left'),
                      (1, 'Center'),
                      (2, 'Right'),
                    ])
                      ChoiceChip(
                        label: Text(entry.$2),
                        selected: data.align == entry.$1,
                        onSelected: data.onAlign == null
                            ? null
                            : (_) => data.onAlign!(entry.$1),
                      ),
                  ],
                ),
                if (data.plain)
                  Text(
                    plainNote,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                _switch(
                  context,
                  label: 'Minimized indicator',
                  description: data.plain
                      ? 'The minimized indicator is a Liquid control. $plainNote'
                      : 'Draws the selection indicator inside a minimized destination circle.',
                  value: data.showIndicator,
                  onChanged: data.onIndicator == null
                      ? null
                      : (_) => data.onIndicator!(),
                ),
                const _Heading('Search'),
                _switch(
                  context,
                  label: 'Search',
                  description: data.lab
                      ? 'Adds a separate Search control beside the Lab destinations. It does not use one of the counted destinations.'
                      : 'Shows Search. Plain places it in the bar and types on the page. Liquid can keep it trailing or in the row.',
                  value: data.search,
                  onChanged: (_) => data.onSearch(),
                ),
                _switch(
                  context,
                  label: 'Search trails',
                  description: data.plain
                      ? 'Plain always keeps Search in the bar. $plainNote'
                      : 'Search is a trailing control. The previous destination stays selected.',
                  value: data.searchTrails,
                  onChanged: data.onSearchPlacement == null
                      ? null
                      : (value) => data.onSearchPlacement!(value),
                ),
                _switch(
                  context,
                  label: 'Search in the row',
                  description: data.plain
                      ? 'Plain already types on the page. $plainNote'
                      : 'Search is a destination in the row, and the page shows the field.',
                  value: !data.searchTrails,
                  onChanged: data.onSearchPlacement == null
                      ? null
                      : (value) => data.onSearchPlacement!(!value),
                ),
                _switch(
                  context,
                  label: 'Autofocus search',
                  description: 'Requests the keyboard as soon as Search is selected. Off waits for another tap.',
                  value: data.autofocusSearch,
                  onChanged: (_) => data.onAutofocus(),
                ),
                _switch(
                  context,
                  label: 'Keyboard hides accessory',
                  description: 'Removes the top accessory while the keyboard is open. The query and accessory state stay.',
                  value: data.hideAccessory,
                  onChanged: (_) => data.onHideAccessory(),
                ),
                _switch(
                  context,
                  label: 'Keyboard hides previous',
                  description: 'While Liquid Search is open, hides the previous destination and shows a dismiss control. The query stays.',
                  value: data.hidePrevious,
                  onChanged: (_) => data.onHidePrevious(),
                ),
                _switch(
                  context,
                  label: 'Hide Plain with keyboard',
                  description: 'Hides the Plain bar and its accessory while the software keyboard is open, then restores them. Turn this off to lift the Plain bar above the keyboard instead. Liquid Search still sits above the keyboard.',
                  value: data.hidePlainNavigation,
                  onChanged: (_) => data.onHidePlainNavigation(),
                ),
                _switch(
                  context,
                  label: 'Custom dismiss icon',
                  description: data.plain
                      ? 'The dismiss control belongs to Liquid Search. $plainNote'
                      : 'Replaces the default keyboard glyph. The query is still kept.',
                  value: data.customDismiss,
                  onChanged: data.onCustomDismiss == null
                      ? null
                      : (_) => data.onCustomDismiss!(),
                ),
                const _Heading('Accessories'),
                const _Note(
                  'The top slot can be a ready-made media pill, a configured pill, or a fully custom widget. Search can occupy the trailing slot.',
                ),
                _switch(
                  context,
                  label: 'Top accessory',
                  description:
                      'Shows or hides the accessory above the navigation.',
                  value: data.top,
                  onChanged: (_) => data.onTop(),
                ),
                _switch(
                  context,
                  label: 'Trailing slot',
                  description: 'Shows the trailing control. In Lab, Search uses this slot when Search is on.',
                  value: data.trailing,
                  onChanged: (_) => data.onTrailing(),
                ),
                const _Note('Which demonstration occupies the top slot.'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final kind in AccessoryKind.values)
                      ChoiceChip(
                        label: Text(data.accessoryLabel(kind)),
                        selected: data.accessory == kind,
                        onSelected: (_) => data.onAccessory(kind),
                      ),
                  ],
                ),
                _switch(
                  context,
                  label: 'Artwork colors',
                  description: data.plain
                      ? 'Plain media uses the recording palette for its background and text.'
                      : 'Artwork colors are a Plain accessory feature. $plainNote',
                  value: data.artwork,
                  onChanged: data.onArtwork == null
                      ? null
                      : (_) => data.onArtwork!(),
                ),
                _switch(
                  context,
                  label: 'Add action',
                  description: 'Shows the save action on the media accessory.',
                  value: data.addAction,
                  onChanged: (_) => data.onAdd(),
                ),
                _switch(
                  context,
                  label: 'Rewind action',
                  description: 'Shows rewind on the media accessory.',
                  value: data.rewindAction,
                  onChanged: (_) => data.onRewind(),
                ),
                _switch(
                  context,
                  label: 'Tight corners',
                  description: data.plain
                      ? 'Uses a 6-pixel top radius on the Plain media surface.'
                      : 'Corner overrides apply to the Plain media surface. $plainNote',
                  value: data.tightCorners,
                  onChanged: data.onTightCorners == null
                      ? null
                      : (_) => data.onTightCorners!(),
                ),
                _switch(
                  context,
                  label: 'Larger actions',
                  description: 'Gives accessory actions a larger touch target.',
                  value: data.largeActions,
                  onChanged: (_) => data.onLargeActions(),
                ),
                _switch(
                  context,
                  label: 'Horizontal progress',
                  description: 'The active mission uses a tracked bar. Off uses the circular indicator.',
                  value: data.horizontalProgress,
                  onChanged: (_) => data.onHorizontalProgress(),
                ),
                _switch(
                  context,
                  label: 'Several missions',
                  description: 'Replaces the single mission with a summary that opens the mission list.',
                  value: data.severalMissions,
                  onChanged: (_) => data.onSeveralMissions(),
                ),
                const _Heading('Accessory text scrolling'),
                const _Note(
                  'Long titles stay on one line. The playground starts with overflow title scrolling, including while playback is paused. Off keeps the ellipsis. Active scrolls only while media is playing, a game is live, or a mission is running. Subtitles stay still unless you turn them on. Reduced motion keeps the ellipsis.',
                ),
                const _Note('Title scrolling'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in const [
                      (LiquidAccessoryTextScrollPolicy.disabled, 'Title off'),
                      (
                        LiquidAccessoryTextScrollPolicy.whenOverflowing,
                        'Title on overflow',
                      ),
                      (
                        LiquidAccessoryTextScrollPolicy.whenActive,
                        'Title when active',
                      ),
                    ])
                      ChoiceChip(
                        label: Text(entry.$2),
                        selected: data.titleScroll == entry.$1,
                        onSelected: (_) => data.onTitleScroll(entry.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const _Note('Subtitle scrolling'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in const [
                      (
                        LiquidAccessoryTextScrollPolicy.disabled,
                        'Subtitle off',
                      ),
                      (
                        LiquidAccessoryTextScrollPolicy.whenOverflowing,
                        'Subtitle on overflow',
                      ),
                      (
                        LiquidAccessoryTextScrollPolicy.whenActive,
                        'Subtitle when active',
                      ),
                    ])
                      ChoiceChip(
                        label: Text(entry.$2),
                        selected: data.subtitleScroll == entry.$1,
                        onSelected: (_) => data.onSubtitleScroll(entry.$1),
                      ),
                  ],
                ),
                _slider(
                  context,
                  label: 'Scroll speed: ${data.scrollSpeed.round()} px/s',
                  description: 'How quickly overflowing accessory text moves. Artwork, progress, and actions stay still.',
                  value: data.scrollSpeed,
                  min: 8,
                  max: 80,
                  onChanged: data.onScrollSpeed,
                ),
                _slider(
                  context,
                  label:
                      'Initial delay: ${data.scrollInitialDelayMs.round()} ms',
                  description: 'How long overflowing text waits before the first scroll.',
                  value: data.scrollInitialDelayMs,
                  max: 3000,
                  onChanged: data.onScrollInitialDelayMs,
                ),
                _slider(
                  context,
                  label: 'Repeat delay: ${data.scrollRepeatDelayMs.round()} ms',
                  description: 'How long the title waits at the start before scrolling again.',
                  value: data.scrollRepeatDelayMs,
                  max: 3000,
                  onChanged: data.onScrollRepeatDelayMs,
                ),
                _switch(
                  context,
                  label: 'Cart paints surface',
                  description: 'The cart paints its own background. Off asks the dock for the Plain or glass surface, without a second container.',
                  value: data.cartOwnsSurface,
                  onChanged: (_) => data.onCartSurface(),
                ),
                _switch(
                  context,
                  label: 'Custom trailing',
                  description: 'Replaces Search in the trailing slot with a custom widget.',
                  value: data.customTrailing,
                  onChanged: (_) => data.onCustomTrailing(),
                ),
                const _Heading('Advanced customization'),
                const _Note(
                  'Renderer, geometry, and motion. Plain ignores blur, opacity, and width.',
                ),
                _slider(
                  context,
                  label: data.maxWidth <= 0
                      ? 'Dock width: full'
                      : 'Dock width: ${data.maxWidth.round()} px',
                  description: data.plain
                      ? 'Plain is always full width. $plainNote'
                      : 'Maximum width of the floating dock. Full uses the theme default.',
                  value: data.maxWidth,
                  min: 0,
                  max: 640,
                  onChanged: data.onWidth,
                ),
                _slider(
                  context,
                  label: 'Blur: ${data.blur.round()} px',
                  description: data.plain
                      ? 'Plain does not blur. $plainNote'
                      : 'Backdrop blur radius. Zero skips the filter.',
                  value: data.blur,
                  max: 50,
                  onChanged: data.onBlur,
                ),
                _slider(
                  context,
                  label: 'Radius: ${data.radius.round()} px',
                  description: 'Corner radius of the floating dock.',
                  value: data.radius,
                  min: 12,
                  max: 40,
                  onChanged: data.onRadius,
                ),
                _slider(
                  context,
                  label: 'Indicator: ${data.indicatorMs.round()} ms',
                  description:
                      'How long the selection indicator takes to move.',
                  value: data.indicatorMs,
                  max: 600,
                  onChanged: data.onIndicatorMs,
                ),
                _slider(
                  context,
                  label:
                      'Glass opacity: ${data.opacity <= 0 ? 'theme' : data.opacity.toStringAsFixed(2)}',
                  description: data.plain
                      ? 'Plain paints an opaque bar. $plainNote'
                      : 'Opacity of the glass fill. Theme uses the preset.',
                  value: data.opacity,
                  onChanged: data.onOpacity,
                ),
                _slider(
                  context,
                  label: 'Accessory gap: ${data.compactGap.round()} px',
                  description: 'Space between a minimized destination and the accessory beside it.',
                  value: data.compactGap,
                  max: 28,
                  onChanged: data.onGap,
                ),
                _slider(
                  context,
                  label: 'Minimize: ${data.minimizeMs.round()} ms',
                  description: 'How long Liquid takes to collapse or expand.',
                  value: data.minimizeMs,
                  max: 400,
                  onChanged: data.onMinimizeMs,
                ),
                const _Heading('Lab controls'),
                const _Note(
                  'Destination count is a Lab demonstration. Media, Games, and Mission keep their own destinations.',
                ),
                _slider(
                  context,
                  key: const Key('lab-destination-count'),
                  label: 'Lab destinations: ${data.count}',
                  description: data.lab
                      ? 'Adds or removes Home, Library, Create, Notes, and Activity, in that order. Search, when on, stays a separate control. The library accepts 2 to 5 destinations.'
                      : labNote!,
                  value: data.count.toDouble(),
                  min: 2,
                  max: 5,
                  divisions: 3,
                  onChanged: data.onCount,
                ),
                const _Heading('Build information'),
                const _Note(
                  'The installed playground version and the commit it was built from.',
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: data.onBuildInfo,
                    child: const Text('Build info'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(
    BuildContext context, {
    required String label,
    required String description,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(description),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _slider(
    BuildContext context, {
    Key? key,
    required String label,
    required String description,
    required double value,
    required ValueChanged<double>? onChanged,
    double min = 0,
    double max = 1,
    int? divisions,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: scheme.onSurface)),
          Text(description, style: TextStyle(color: scheme.onSurfaceVariant)),
          Slider(
            key: key,
            min: min,
            max: max,
            divisions: divisions,
            value: value.clamp(min, max),
            label: label,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
