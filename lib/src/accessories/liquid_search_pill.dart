import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../liquid_dock.dart';
import '../liquid_dock_chrome.dart';
import '../liquid_dock_configuration.dart';
import '../liquid_dock_controller.dart';
import '../liquid_dock_theme.dart';
import 'accessory_glyphs.dart';

/// Search control for the dock's trailing slot.
///
/// Liquid mode has four presentations. Inactive is a circular trailing
/// control. Selected, with the keyboard closed, keeps the previous
/// destination as a circle and expands the field. Focused, with the software
/// keyboard open, can hide that circle; a separate control dismisses the
/// keyboard without clearing the query. Dismissing search restores the
/// previous destination.
///
/// Plain mode paints Search as an ordinary destination. It does not expand
/// into a field.
///
/// Search is not a destination index. Selecting it calls
/// [LiquidDockController.selectTrailing]. [LiquidDockController.clearTrailing]
/// restores the previous destination.
///
/// Pass [textController] or [focusNode] when the application owns them. The
/// pill creates and disposes any that are omitted. Call [LiquidSearchPillState.open]
/// and [LiquidSearchPillState.dismiss] for programmatic focus.
///
/// Results, filtering, and routing stay in the application. The dock does not
/// add the keyboard inset to its height. Lift the dock with the scaffold when
/// the keyboard should sit below it.
class LiquidSearchPill extends StatefulWidget {
  /// Creates a search pill.
  const LiquidSearchPill({
    super.key,
    this.textController,
    this.focusNode,
    this.hint = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onDismiss,
    this.expandFullyOnFocus = false,
    this.autofocusOnSelect = false,
    this.icon,
    this.clearIcon,
    this.dismissIcon,
    this.foregroundColor,
    this.searchLabel = 'Search',
    this.clearLabel = 'Clear search',
    this.dismissLabel = 'Dismiss search',
  });

  /// Text value. The caller disposes a controller it supplies.
  final TextEditingController? textController;

  /// Focus node. The caller disposes a node it supplies.
  final FocusNode? focusNode;

  /// Hint shown while the field is empty.
  final String hint;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the field is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button empties the field.
  final VoidCallback? onClear;

  /// Called after dismiss restores the previous destination.
  final VoidCallback? onDismiss;

  /// Whether selecting Search requests the software keyboard.
  ///
  /// False keeps a two-stage interaction: the first activation selects Search
  /// and the field itself requests focus. True requests focus once the field
  /// is mounted, without a timed delay.
  final bool autofocusOnSelect;

  /// Whether focus gives the field the whole row.
  ///
  /// False keeps the previous destination as a compact circle, which is the
  /// usual expanded search. True switches the trailing layout to
  /// [LiquidDockTrailingLayout.unchanged] while the field is focused and
  /// restores the previous layout when focus leaves.
  final bool expandFullyOnFocus;

  /// Icon used for the resting control and the field. Null draws a glass.
  final Widget? icon;

  /// Clear button icon. Null draws a close mark.
  final Widget? clearIcon;

  /// Dismiss button icon. Null draws a close mark.
  final Widget? dismissIcon;

  /// Icon and text color. Null uses the ambient default.
  final Color? foregroundColor;

  /// Spoken label for the resting control and the field.
  final String searchLabel;

  /// Spoken label for the clear button.
  final String clearLabel;

  /// Spoken label for the dismiss button.
  final String dismissLabel;

  @override
  State<LiquidSearchPill> createState() => LiquidSearchPillState();
}

/// State for [LiquidSearchPill].
///
/// Use a [GlobalKey] when the application needs to open or dismiss search
/// without a gesture on the pill.
class LiquidSearchPillState extends State<LiquidSearchPill> {
  TextEditingController? _ownedText;
  FocusNode? _ownedFocus;
  LiquidDockController? _dock;
  LiquidDockTrailingLayout? _layoutBeforeFullWidth;
  final GlobalKey<EditableTextState> _editableKey =
      GlobalKey<EditableTextState>();
  bool _focusQueued = false;
  var _focusAttempts = 0;

  TextEditingController get _text => widget.textController ?? _ownedText!;

  FocusNode get _focus => widget.focusNode ?? _ownedFocus!;

  @override
  void initState() {
    super.initState();
    if (widget.textController == null) {
      _ownedText = TextEditingController();
    }
    if (widget.focusNode == null) {
      _ownedFocus = FocusNode();
    }
    _text.addListener(_onText);
    _focus.addListener(_onFocus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dock = LiquidDock.maybeOf(context);
    if (!identical(_dock, dock)) {
      _dock?.removeListener(_onDock);
      _dock = dock;
      _dock?.addListener(_onDock);
    }
  }

  void _onDock() {
    final selected = _dock?.trailingSelected ?? false;
    if (!selected && _focus.hasFocus) {
      _focus.unfocus();
    } else if (widget.autofocusOnSelect &&
        selected &&
        (_dock?.trailingExpanded ?? false) &&
        !_focus.hasFocus) {
      _requestFocusWhenMounted();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _requestFocusWhenMounted() {
    if (_focusQueued || _focus.hasFocus) {
      return;
    }
    _focusQueued = true;
    _focusAttempts = 0;
    _pumpFocus();
  }

  void _pumpFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusQueued = false;
      if (!mounted || !(_dock?.trailingSelected ?? false)) {
        return;
      }
      if (_focus.context == null && _focusAttempts < 2) {
        _focusAttempts += 1;
        _focusQueued = true;
        _pumpFocus();
        return;
      }
      _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(LiquidSearchPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.textController != widget.textController) {
      (oldWidget.textController ?? _ownedText)?.removeListener(_onText);
      if (widget.textController == null) {
        _ownedText ??= TextEditingController();
      } else {
        _ownedText?.dispose();
        _ownedText = null;
      }
      _text.addListener(_onText);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocus)?.removeListener(_onFocus);
      if (widget.focusNode == null) {
        _ownedFocus ??= FocusNode();
      } else {
        _ownedFocus?.dispose();
        _ownedFocus = null;
      }
      _focus.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    _dock?.removeListener(_onDock);
    _text.removeListener(_onText);
    _focus.removeListener(_onFocus);
    _ownedText?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _onText() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Selects Search. Focus follows [autofocusOnSelect] unless [focus] is set.
  void open({bool? focus}) {
    final dock = LiquidDock.maybeOf(context);
    if (LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain) {
      dock?.selectTrailing();
      return;
    }
    dock?.selectTrailing(expanded: true);
    if (focus ?? widget.autofocusOnSelect) {
      _requestFocusWhenMounted();
    }
  }

  /// Unfocuses the field and restores the previous destination.
  void dismiss() {
    _restoreLayout();
    _focus.unfocus();
    LiquidDock.maybeOf(context)?.clearTrailing();
    widget.onDismiss?.call();
  }

  void _clear() {
    final keepFocus = _focus.hasFocus;
    _text.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    if (keepFocus) {
      _openKeyboard();
    }
  }

  /// Requests focus and shows the software keyboard immediately.
  ///
  /// Android Back can hide the keyboard while the field stays focused. A later
  /// tap must show the keyboard again without waiting for a layout animation.
  void _openKeyboard() {
    if (!_focus.hasFocus) {
      _focus.requestFocus();
    }
    final editable = _editableKey.currentState;
    if (editable != null) {
      editable.requestKeyboard();
      return;
    }
    SystemChannels.textInput.invokeMethod<void>('TextInput.show');
  }

  void _onFocus() {
    final dock = LiquidDock.maybeOf(context);
    if (widget.expandFullyOnFocus && dock != null) {
      if (_focus.hasFocus) {
        _layoutBeforeFullWidth ??= dock.trailingLayout;
        if (dock.trailingLayout != LiquidDockTrailingLayout.unchanged) {
          dock.setTrailingLayout(LiquidDockTrailingLayout.unchanged);
        }
        if (!dock.trailingExpanded) {
          dock.setTrailingExpanded(true);
        }
      } else {
        _restoreLayout();
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _restoreLayout() {
    final dock = LiquidDock.maybeOf(context);
    final saved = _layoutBeforeFullWidth;
    _layoutBeforeFullWidth = null;
    if (dock != null && saved != null && dock.trailingLayout != saved) {
      dock.setTrailingLayout(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dock = LiquidDock.maybeOf(context);
    final expanded = dock?.trailingExpanded ?? _focus.hasFocus;
    final color =
        widget.foregroundColor ??
        LiquidDockThemeHost.maybeOf(context)?.labelColor ??
        DefaultTextStyle.of(context).style.color ??
        const Color(0xFFFFFFFF);
    final icon = widget.icon ?? AccessoryGlyph.search(color: color);
    if (LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain) {
      final selected = dock?.trailingSelected ?? false;
      return Semantics(
        button: true,
        label: widget.searchLabel,
        selected: selected,
        container: true,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => LiquidDock.maybeOf(context)?.selectTrailing(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(dimension: 24, child: icon),
              const SizedBox(height: 2),
              Text(
                widget.searchLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }
    if (!expanded) {
      return Semantics(
        button: true,
        label: widget.searchLabel,
        selected: dock?.trailingSelected ?? false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: Center(child: icon),
        ),
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.searchLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return _expandedField(color, icon, constraints);
        },
      ),
    );
  }

  /// Fits the field into the slot while it is still the compact circle.
  Widget _expandedField(Color color, Widget icon, BoxConstraints constraints) {
    final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;
    final height = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : 48.0;
    if (width < 1 || height < 1) {
      return const SizedBox.shrink();
    }
    final iconExtent = math.min(22.0, math.min(width, height));
    final hit = height >= 48 ? 48.0 : math.min(44.0, height);
    final pad = width >= 180 ? 12.0 : (width >= 120 ? 8.0 : 0.0);
    final inner = math.max(0.0, width - pad * 2);
    const fieldMin = 8.0;
    final showClear =
        _text.text.isNotEmpty && inner >= iconExtent + fieldMin + hit;
    final buttons = showClear ? 1 : 0;
    final fixed = iconExtent + hit * buttons;
    final gap = inner >= fixed + fieldMin + 8 * (buttons + 1) ? 8.0 : 0.0;
    final glyph = SizedBox.square(
      key: const Key('liquid-dock-search-glyph'),
      dimension: iconExtent,
      child: icon,
    );
    if (inner < iconExtent) {
      return Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: glyph),
      );
    }
    const fieldStyle = TextStyle(fontSize: 16, height: 1.2);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _openKeyboard(),
      child: SizedBox(
        key: const Key('liquid-dock-search-field'),
        width: width,
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              glyph,
              if (gap > 0) SizedBox(width: gap),
              Expanded(
                child: ClipRect(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        if (_text.text.isEmpty)
                          IgnorePointer(
                            child: Text(
                              widget.hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: fieldStyle.copyWith(
                                color: color.withValues(alpha: 0.62),
                              ),
                              strutStyle: const StrutStyle(
                                fontSize: 16,
                                height: 1.2,
                                forceStrutHeight: true,
                              ),
                            ),
                          ),
                        EditableText(
                          key: _editableKey,
                          controller: _text,
                          focusNode: _focus,
                          style: fieldStyle.copyWith(color: color),
                          strutStyle: const StrutStyle(
                            fontSize: 16,
                            height: 1.2,
                            forceStrutHeight: true,
                          ),
                          cursorColor: color,
                          backgroundCursorColor: const Color(0x00000000),
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.search,
                          onChanged: widget.onChanged,
                          onSubmitted: widget.onSubmitted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (showClear) ...[
                if (gap > 0) SizedBox(width: gap),
                _IconButton(
                  label: widget.clearLabel,
                  extent: math.min(hit, height),
                  visual: math.min(16.0, hit * 0.4),
                  alignVisualToTrailing: true,
                  onPressed: _clear,
                  child: KeyedSubtree(
                    key: const Key('liquid-dock-search-clear-glyph'),
                    child:
                        widget.clearIcon ?? AccessoryGlyph.clear(color: color),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.label,
    required this.extent,
    required this.visual,
    required this.onPressed,
    required this.child,
    this.alignVisualToTrailing = false,
  });

  final String label;
  final double extent;
  final double visual;
  final VoidCallback onPressed;
  final Widget child;

  /// Places the glyph on the trailing edge of the unchanged hit target.
  ///
  /// The clear mark is smaller than the leading search icon. Centering it in
  /// the 44–48 pixel target left extra trailing space. Trailing alignment
  /// matches the leading icon inset and still keeps the full target.
  final bool alignVisualToTrailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          width: extent,
          height: extent,
          child: Align(
            alignment: alignVisualToTrailing
                ? AlignmentDirectional.centerEnd
                : Alignment.center,
            child: SizedBox.square(dimension: visual, child: child),
          ),
        ),
      ),
    );
  }
}
