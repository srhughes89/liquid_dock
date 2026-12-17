import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../liquid_dock_item.dart';
import '../liquid_dock_theme.dart';

/// One destination control shared by the plain and glass renderers.
class DockDestination extends StatefulWidget {
  /// Creates a destination control.
  const DockDestination({
    super.key,
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.theme,
    required this.labelLines,
    required this.onActivate,
  });

  /// Destination to display.
  final LiquidDockItem item;

  /// Whether this destination is the active one.
  final bool selected;

  /// Whether the visual label is painted.
  final bool showLabel;

  /// Tokens for color, type, and touch size.
  final LiquidDockTheme theme;

  /// Maximum label lines. The text ellipsizes only after this many lines.
  final int labelLines;

  /// Called for a tap or a keyboard activation.
  final VoidCallback onActivate;

  @override
  State<DockDestination> createState() => _DockDestinationState();
}

class _DockDestinationState extends State<DockDestination> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? widget.theme.selectedColor
        : widget.theme.unselectedColor;
    final labelColor = widget.selected
        ? widget.theme.selectedColor
        : widget.theme.labelColor;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.item.semanticsLabel,
      child: ExcludeSemantics(
        child: Focus(
          onFocusChange: (focused) => setState(() => _focused = focused),
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent) {
              return KeyEventResult.ignored;
            }
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.enter ||
                key == LogicalKeyboardKey.space) {
              widget.onActivate();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onActivate,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: widget.theme.minTouchTarget,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.theme.radius),
                    border: Border.all(
                      color: _focused
                          ? widget.theme.selectedColor
                          : const Color(0x00000000),
                      width: _focused ? 2 : 0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconTheme(
                        data: IconThemeData(
                          color: color,
                          size: widget.selected
                              ? widget.theme.selectedIconSize
                              : widget.theme.iconSize,
                        ),
                        child: widget.selected
                            ? (widget.item.selectedIcon ?? widget.item.icon)
                            : widget.item.icon,
                      ),
                      if (widget.showLabel)
                        SizedBox(height: widget.theme.iconLabelGap),
                      if (widget.showLabel)
                        Text(
                          widget.item.label,
                          maxLines: widget.labelLines,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: labelColor,
                            fontSize: widget.theme.labelFontSize,
                            height: widget.theme.labelHeight,
                            fontWeight: widget.selected
                                ? widget.theme.labelWeight
                                : FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
