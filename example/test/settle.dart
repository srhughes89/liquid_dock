import 'package:flutter_test/flutter_test.dart';

/// Advances playground animations without waiting for a marquee to finish.
///
/// Accessory text scrolling repeats while a long title is active, so
/// [WidgetTester.pumpAndSettle] does not return.
Future<void> settlePlayground(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
