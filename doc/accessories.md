# Accessories

Liquid Dock places two optional slots. The library owns where they sit, how they resize, and how they animate. The application owns the widgets, the data, and whether a slot is present.

`LiquidAccessoryPill` is the general-purpose pill. `LiquidMediaPill` is a media layout built on that pill. `LiquidSearchPill` is a trailing search field. An application can ignore all three and pass any widget.

There are no game, mission, cart, or download types in the package. The example builds those with `LiquidAccessoryPill`.

## Layout

| Navigation | Top accessory | Trailing accessory |
| --- | --- | --- |
| Expanded liquid row | Above the row, the width of the dock, still tappable | Compact control at the end of the row |
| Minimized liquid row | In the gap between the destination circle and the trailing control, vertically centered with them | Compact circle, unless its content is expanded |
| Expanded trailing content | Stays in its current band | Grows beside the previous destination. `compactWhenSelected` keeps that destination as a circle. `unchanged` hides the cluster and gives the trailing content the whole row |
| Plain row | Stays above the bar, including while the cluster is compact | Compact or expanded on the bar |
| Minimization disabled | Follows the expanded rules until `collapse()` is called | Same |
| No trailing widget | The top accessory still spans the dock when expanded. When minimized, it uses the space that remains beside the destination circle | — |
| No top widget | The row is only destinations and the trailing slot | Unchanged |

`LiquidDockTheme.compactGap` insets the minimized middle accessory from the circles on either side. The default is 8. `LiquidDockTheme.compactIndicator` is `visible` by default, so a minimized destination draws the expanded indicator inside its circle. Set it to `hidden` for a uniform circle. The expanded indicator geometry does not change.

Positioning does not read playback, search text, or any other application state. Hiding an accessory is done by passing null.

## Search

`LiquidSearchPill` belongs in the trailing slot. It is not a destination index. `selectedIndex` stays on the previous item while search is open. `dismiss()` calls `clearTrailing()`, which restores that item.

The resting control is a circle. Tapping it, or calling `LiquidSearchPillState.open()`, selects the trailing slot expanded. `autofocusOnSelect` defaults to false, so that first activation does not request the keyboard. A later tap anywhere in the expanded field requests focus and shows the software keyboard, including after Android Back hides the keyboard while the field is still focused. Set `autofocusOnSelect: true` when the first activation should open the keyboard. `expandFullyOnFocus` (default false) switches the trailing layout to `unchanged` while the field is focused and restores the previous layout when focus leaves.

Pass `textController` and `focusNode` when the application should own them. The pill creates and disposes whichever you omit. Do not dispose a controller the pill created. The pill does not dispose one you passed in.

`onChanged` and `onSubmitted` report text. They do not filter, search, or route. The clear button empties the field and keeps Search selected. `LiquidSearchPillState.dismiss` restores the previous destination and unfocuses. Selecting a destination also leaves Search.

The dock does not add the keyboard inset to its height. A standard `Scaffold.bottomNavigationBar` must be padded with `viewInsets` once. The scaffold resizes the body and does not lift the bar. A stacked dock must add `viewInsets` once and set `resizeToAvoidBottomInset: false`. Keyboard dismiss hides the keyboard and keeps Search selected. Search dismiss restores the previous destination. The previous destination, keyboard-dismiss control, and a top accessory hidden by `hideTopAccessoryWhenKeyboardOpen` follow the keyboard inset while it opens and closes. Plain navigation hides by default while the keyboard is open, unless the focused field is inside the dock. `hidePlainNavigationWhenKeyboardOpen: false` leaves that bar for the application to position. A focused search does not hide the top accessory on its own. Keep the accessory mounted and set `hideTopAccessoryWhenKeyboardOpen` when it should leave with the keyboard. The example exposes that as "Keyboard hides accessory", on by default.

Labels, icons, hint, and colors are constructor arguments. The resting control's semantic label defaults to "Search". The field is a text field. Clear is a button. The layout follows the ambient text direction.

## Media

`LiquidMediaPill` shows optional artwork, a title, a subtitle, and a play/pause button. `playing` and `onPlayPause` are application state. The pill does not own a player.

The subtitle stays when the dock minimizes if the slot is wide enough (at least 88) and tall enough for both lines after text scaling. A narrow slot drops the subtitle instead of overflowing. Minimizing is not, by itself, a reason to drop it.

`controls` replaces the default play button when the application draws its own.

Title and subtitle stay on one line. The default is ellipsis. Pass `textScroll` to opt into marquee scrolling. `LiquidAccessoryTextScroll.recommended` scrolls each overflowing line while `playing` is true. The application does not create an animation controller.

```dart
LiquidMediaPill(
  title: 'Evening session from the north hall archive',
  subtitle: 'North hall',
  playing: playing,
  onPlayPause: togglePlayback,
  textScroll: LiquidAccessoryTextScroll.recommended,
)
```

`LiquidAccessoryStyle.spacing` is the gap between artwork, title, and the action group. `actionSpacing` is the gap between consecutive actions. Null `actionSpacing` uses `spacing`. `LiquidAccessoryAction.spacing` overrides the gap before that one action. The same rules apply to media and generic pills in Plain and Liquid, including a third action and later ones. Icon size and the independent hit target stay unchanged.

## Generic pill

```dart
LiquidAccessoryPill(
  title: 'North pier survey',
  subtitle: 'In progress',
  progress: 0.62,
  onPressed: openMission,
  accessoryActions: [pauseAction],
)
```

`leading`, `artwork`, `title`, `subtitle`, `child`, `builder`, `actions`, and `progress` are all optional. `builder` receives a `LiquidAccessoryPresentation` with `compact`, `betweenControls`, `maxWidth`, `maxHeight`, `style`, `keyboardVisible`, and `reduceMotion`, so custom content can change with the slot. A `child` or `builder` replaces the title column.

`textScroll` configures title and subtitle independently. `LiquidAccessoryTextScrollPolicy.disabled` keeps the ellipsis. `whenOverflowing` scrolls whenever the line is wider than its slot. `whenActive` also requires `textScrollActive`. Speed, initial delay, repeat delay, and repeat gap are fields on `LiquidAccessoryTextScroll`. Reduced motion keeps the ellipsis. Semantics still expose the complete title.

```dart
LiquidAccessoryPill(
  title: 'Harbor Raid across the western quay after nightfall',
  subtitle: 'Active · Round 3',
  textScroll: LiquidAccessoryTextScroll.recommended,
  textScrollActive: sessionLive,
  onPressed: openScoreboard,
)
```

A custom bar that does not use `LiquidAccessoryPill` can place `LiquidAccessoryScrollingText` on the title line. The widget owns the ticker. Pass `policy` and `active`. Leave speed and delays at the defaults unless the bar needs different timing. Keep the subtitle, artwork, and actions outside that widget so they stay still.

```dart
LiquidAccessoryScrollingText(
  text: title,
  policy: LiquidAccessoryTextScrollPolicy.whenOverflowing,
  active: playing,
  style: titleStyle,
)
```

Complete file: `example/lib/guides/custom_now_playing.dart`.

`progress` draws a determinate horizontal bar with a track. `LiquidAccessoryProgress` can instead draw a ring, optional center text such as `62%` or `4/12`, an indeterminate indicator, and its own colors and size. The number stays application-owned. A tap on the indicator does not activate the pill body.

A null `LiquidAccessoryStyle` leaves the pill transparent and the dock plate shows through. Set `fillColor`, `blurSigma`, or `borderColor` when the pill should paint its own surface, including outside a dock.

## Custom widgets

Three levels stay supported: a media pill, a generic pill, and any Flutter widget. A custom widget reads `LiquidDockSlot` for appearance, minimization, size, keyboard visibility, reduced motion, and theme. Wrap it in `LiquidDockAccessory` when it should use the dock's Plain or glass container. Set `useDockSurface: false` when the widget paints its own background. The dock then does not add a second surface. The widget stays mounted across the supported expand and minimize transitions.

## Combinations

| Configuration | What the dock shows |
| --- | --- |
| Both slots null | Destinations only |
| Search only | Trailing search. No top band |
| Generic, media, or custom top only | Top slot. No trailing circle |
| Search and a top accessory | Both. Search does not remove the top accessory |
| Search selected | Previous destination stays selected. Trailing content expands |
| Search focused, keyboard open | Same layout, unless the app passes a null accessory or lifts the dock |
| Search dismissed | Previous destination restored. Field unfocused |
| Expanded navigation | Top accessory above the row |
| Minimized navigation | Top accessory between the circles |
| Minimization disabled | Expanded layout until `collapse()` |
| Plain navigation | Top accessory stays above the bar |
| Opaque theme or zero blur | Solid fill, no backdrop filter |
| Theme changed at runtime | Slots and selection stay. Paint updates |

## Accessibility

Destinations expose a selected state. Search exposes a button, then a text field, plus a clear button. The dock keyboard-dismiss control hides the keyboard and keeps Search selected. Accessory actions and the media play control are buttons with labels. Default colors are the theme's selected and unselected colors, which stay apart from the page in both light and dark presets. The indicator is a separate neutral fill.

The expanded search clear control uses a 44 logical pixel target when the slot is at least that tall. A slot at least 48 tall uses a 48 pixel target. The clear mark sits on the trailing edge of that target so its inset matches the leading search icon. The layout follows the ambient text direction. On a frame where the slot is still the compact circle, the search field drops its buttons rather than overflow. Content that is on screen stays in the semantics tree during the transition.
