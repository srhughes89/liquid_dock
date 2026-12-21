# Custom accessory widgets

Any widget can occupy a slot. Built-in pills are optional.

![Custom cart accessory](../images/custom-cart.png)

A custom accessory should read `LiquidDockSlot` and change layout when `minimized` is true.

```dart
class RecordingChip extends StatelessWidget {
  const RecordingChip({super.key});

  @override
  Widget build(BuildContext context) {
    final slot = LiquidDockSlot.maybeOf(context);
    final minimized = slot?.minimized ?? false;
    return LiquidDockAccessory(
      useDockSurface: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE61C1C1E),
          borderRadius: BorderRadius.circular(minimized ? 18 : 22),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: minimized ? 10 : 14,
            vertical: minimized ? 6 : 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fiber_manual_record, color: Color(0xFFFF453A)),
              if (!minimized) ...[
                const SizedBox(width: 8),
                const Text(
                  'Recording',
                  style: TextStyle(color: Color(0xFFF5F5F7)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

- Omit `LiquidDockAccessory` and Liquid slots stay plated while Plain slots stay unplated.
- `useDockSurface: true` asks the dock to paint the slot surface.
- `useDockSurface: false` is for a child that already paints its own surface. The dock then does not add a second background.

A custom Now Playing bar can sit above the dock, keep its own artwork, subtitle, and buttons, and put `LiquidAccessoryScrollingText` on the title:

```dart
LiquidAccessoryScrollingText(
  text: 'Evening session from the north hall archive',
  policy: LiquidAccessoryTextScrollPolicy.whenOverflowing,
  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
)
```

The subtitle stays a normal ellipsis `Text`. An overflowing title scrolls while playback is paused or playing. Reduced motion keeps the ellipsis.

Complete files: `example/lib/guides/custom_accessory.dart` and `example/lib/guides/custom_now_playing.dart`.

Next: [Responsive layouts](11-responsive.md).
