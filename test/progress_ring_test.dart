import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  const darkGround = Color(0xFF141614);
  const darkInk = Color(0xFFF7F4EF);
  const lightGround = Color(0xFFF4F1EA);
  const lightInk = Color(0xFF141210);

  testWidgets('the circular indicator paints an arc and a track', (
    tester,
  ) async {
    await _show(
      tester,
      ground: darkGround,
      child: _pill(darkInk),
      width: 280,
      height: 64,
    );
    expect(
      await _ringPixels(tester, plate: darkGround, ink: darkInk),
      paintsBothColors,
    );

    await _show(
      tester,
      ground: lightGround,
      child: _pill(lightInk),
      width: 280,
      height: 64,
    );
    expect(
      await _ringPixels(tester, plate: lightGround, ink: lightInk),
      paintsBothColors,
    );
  });

  testWidgets('the ring stays painted in a minimized slot', (tester) async {
    await _show(
      tester,
      ground: darkGround,
      width: 168,
      height: 36,
      child: LiquidDockSlot(
        compact: true,
        betweenControls: true,
        maxWidth: 168,
        maxHeight: 36,
        reduceMotion: true,
        child: _pill(darkInk),
      ),
    );
    expect(
      tester
          .getSize(find.byKey(const Key('liquid-dock-progress')))
          .shortestSide,
      greaterThan(8),
    );
    expect(
      await _ringPixels(tester, plate: darkGround, ink: darkInk),
      paintsBothColors,
    );
  });
}

const Matcher paintsBothColors = _PaintsBothColors();

Widget _pill(Color ink) {
  return LiquidAccessoryPill(
    title: 'North pier survey',
    subtitle: 'Running',
    style: LiquidAccessoryStyle(progressColor: ink),
    progressIndicator: const LiquidAccessoryProgress(
      kind: LiquidAccessoryProgressKind.circular,
      value: 0.62,
      label: '62%',
      strokeWidth: 4,
      extent: 36,
    ),
  );
}

Future<void> _show(
  WidgetTester tester, {
  required Color ground,
  required Widget child,
  required double width,
  required double height,
}) {
  return tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(
          size: Size(400, 800),
          disableAnimations: true,
        ),
        child: Center(
          child: RepaintBoundary(
            key: const Key('ring-plate'),
            child: ColoredBox(
              color: ground,
              child: SizedBox(width: width, height: height, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<({int arc, int track})> _ringPixels(
  WidgetTester tester, {
  required Color plate,
  required Color ink,
}) async {
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('ring-plate')),
  );
  final snapshot = await tester.runAsync(
    () => boundary.toImage(pixelRatio: 3),
  );
  final image = snapshot!;
  final data = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  final bytes = data!.buffer.asUint8List();
  final box = tester.getRect(find.byKey(const Key('liquid-dock-progress')));
  final origin = tester.getTopLeft(find.byKey(const Key('ring-plate')));
  const ratio = 3.0;
  final center = (box.center - origin) * ratio;
  final radius = box.shortestSide / 2 * ratio;
  const stroke = 4.0 * ratio;
  final inner = radius - stroke - 2;
  final outer = radius + 2;
  final track = _blend(plate, ink, 0.28);
  var arc = 0;
  var trackCount = 0;
  final left = (center.dx - outer).floor();
  final right = (center.dx + outer).ceil();
  final top = (center.dy - outer).floor();
  final bottom = (center.dy + outer).ceil();
  for (var y = top; y <= bottom; y++) {
    for (var x = left; x <= right; x++) {
      if (x < 0 || y < 0 || x >= image.width || y >= image.height) {
        continue;
      }
      final dx = x + 0.5 - center.dx;
      final dy = y + 0.5 - center.dy;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance < inner || distance > outer) {
        continue;
      }
      final index = (y * image.width + x) * 4;
      if (_near(bytes, index, ink, 48)) {
        arc += 1;
      } else if (_near(bytes, index, track, 42)) {
        trackCount += 1;
      }
    }
  }
  image.dispose();
  return (arc: arc, track: trackCount);
}

Color _blend(Color ground, Color ink, double alpha) {
  double mix(double base, double paint) => base * (1 - alpha) + paint * alpha;
  return Color.from(
    alpha: 1,
    red: mix(ground.r, ink.r),
    green: mix(ground.g, ink.g),
    blue: mix(ground.b, ink.b),
  );
}

bool _near(List<int> bytes, int index, Color color, int tolerance) {
  final red = (color.r * 255).round();
  final green = (color.g * 255).round();
  final blue = (color.b * 255).round();
  return (bytes[index] - red).abs() <= tolerance &&
      (bytes[index + 1] - green).abs() <= tolerance &&
      (bytes[index + 2] - blue).abs() <= tolerance;
}

class _PaintsBothColors extends Matcher {
  const _PaintsBothColors();

  @override
  bool matches(Object? item, Map<dynamic, dynamic> matchState) {
    if (item is! ({int arc, int track})) {
      return false;
    }
    matchState['arc'] = item.arc;
    matchState['track'] = item.track;
    return item.arc >= 24 && item.track >= 24;
  }

  @override
  Description describe(Description description) {
    return description.add('a painted progress arc and a painted track');
  }

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map<dynamic, dynamic> matchState,
    bool verbose,
  ) {
    return mismatchDescription.add(
      'arc pixels ${matchState['arc']}, track pixels ${matchState['track']}',
    );
  }
}
