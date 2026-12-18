import 'package:flutter/widgets.dart';

/// Small glyphs drawn without a Material icon font.
class AccessoryGlyph extends StatelessWidget {
  /// Magnifying glass.
  const AccessoryGlyph.search({super.key, required this.color, this.size = 22})
    : _kind = _GlyphKind.search;

  /// Close mark.
  const AccessoryGlyph.clear({super.key, required this.color, this.size = 16})
    : _kind = _GlyphKind.clear;

  /// Play triangle.
  const AccessoryGlyph.play({super.key, required this.color, this.size = 18})
    : _kind = _GlyphKind.play;

  /// Pause bars.
  const AccessoryGlyph.pause({super.key, required this.color, this.size = 18})
    : _kind = _GlyphKind.pause;

  /// Keyboard with a downward chevron.
  const AccessoryGlyph.keyboardDismiss({
    super.key,
    required this.color,
    this.size = 24,
  }) : _kind = _GlyphKind.keyboard;

  final _GlyphKind _kind;

  /// Glyph color.
  final Color color;

  /// Square extent.
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(kind: _kind, color: color),
    );
  }
}

enum _GlyphKind { search, clear, play, pause, keyboard }

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({required this.kind, required this.color});

  final _GlyphKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.1
      ..strokeCap = StrokeCap.round;
    switch (kind) {
      case _GlyphKind.search:
        final radius = size.shortestSide * 0.28;
        final center = Offset(size.width * 0.42, size.height * 0.42);
        canvas.drawCircle(center, radius, paint);
        canvas.drawLine(
          center + Offset(radius * 0.7, radius * 0.7),
          Offset(size.width * 0.82, size.height * 0.82),
          paint,
        );
      case _GlyphKind.clear:
        final inset = size.shortestSide * 0.22;
        canvas.drawLine(
          Offset(inset, inset),
          Offset(size.width - inset, size.height - inset),
          paint,
        );
        canvas.drawLine(
          Offset(size.width - inset, inset),
          Offset(inset, size.height - inset),
          paint,
        );
      case _GlyphKind.play:
        final fill = Paint()..color = color;
        final path = Path()
          ..moveTo(size.width * 0.32, size.height * 0.18)
          ..lineTo(size.width * 0.82, size.height * 0.5)
          ..lineTo(size.width * 0.32, size.height * 0.82)
          ..close();
        canvas.drawPath(path, fill);
      case _GlyphKind.pause:
        final fill = Paint()..color = color;
        final bar = size.width * 0.18;
        final gap = size.width * 0.16;
        final left = size.width * 0.28;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, size.height * 0.18, bar, size.height * 0.64),
            Radius.circular(bar / 2),
          ),
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              left + bar + gap,
              size.height * 0.18,
              bar,
              size.height * 0.64,
            ),
            Radius.circular(bar / 2),
          ),
          fill,
        );
      case _GlyphKind.keyboard:
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.06,
            size.height * 0.08,
            size.width * 0.88,
            size.height * 0.5,
          ),
          Radius.circular(size.shortestSide * 0.08),
        );
        canvas.drawRRect(body, paint);
        final key = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        final keyH = size.height * 0.07;
        final keyR = Radius.circular(keyH / 2);
        for (var row = 0; row < 2; row++) {
          final count = row == 0 ? 4 : 3;
          final span = size.width * 0.68;
          final keyW = span / (count * 1.6);
          final gap = (span - keyW * count) / (count - 1);
          final left = (size.width - span) / 2;
          final top = size.height * (row == 0 ? 0.18 : 0.32);
          for (var index = 0; index < count; index++) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(left + index * (keyW + gap), top, keyW, keyH),
                keyR,
              ),
              key,
            );
          }
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * 0.28,
              size.height * 0.44,
              size.width * 0.44,
              keyH,
            ),
            keyR,
          ),
          key,
        );
        final mid = size.width * 0.5;
        final tip = Offset(mid, size.height * 0.92);
        canvas.drawLine(
          Offset(size.width * 0.3, size.height * 0.72),
          tip,
          paint,
        );
        canvas.drawLine(
          tip,
          Offset(size.width * 0.7, size.height * 0.72),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
