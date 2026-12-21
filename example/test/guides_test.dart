// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_dock/liquid_dock.dart';
import 'package:liquid_dock_example/guides/artwork_colors.dart';
import 'package:liquid_dock_example/guides/basic_navigation.dart';
import 'package:liquid_dock_example/guides/custom_accessory.dart';
import 'package:liquid_dock_example/guides/custom_now_playing.dart';
import 'package:liquid_dock_example/guides/keyboard.dart';
import 'package:liquid_dock_example/guides/media.dart';
import 'package:liquid_dock_example/guides/migration.dart';
import 'package:liquid_dock_example/guides/plain_and_liquid.dart';
import 'package:liquid_dock_example/guides/progress.dart';
import 'package:liquid_dock_example/guides/responsive.dart';
import 'package:liquid_dock_example/guides/scroll_minimization.dart';
import 'package:liquid_dock_example/guides/search.dart';
import 'package:liquid_dock_example/guides/stacked_keyboard.dart';
import 'package:liquid_dock_example/guides/summary_tasks.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(app);
    await tester.pump();
  }

  testWidgets('basic navigation guide shows three destinations', (
    tester,
  ) async {
    await pumpApp(tester, const BasicNavigationApp());
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsWidgets);
  });

  testWidgets('plain and liquid guide switches style', (tester) async {
    await pumpApp(tester, const PlainAndLiquidApp());
    expect(find.text('Use Plain'), findsOneWidget);
    await tester.tap(find.text('Use Plain'));
    await tester.pumpAndSettle();
    expect(find.text('Use Liquid'), findsOneWidget);
    expect(find.byType(LiquidDock), findsOneWidget);
  });

  testWidgets('scroll minimization guide forwards a downward scroll', (
    tester,
  ) async {
    await pumpApp(tester, const ScrollMinimizationApp());
    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pumpAndSettle();
    final dock = tester.widget<LiquidDock>(find.byType(LiquidDock));
    expect(dock.controller!.scrollCollapsed, isTrue);
  });

  testWidgets('search guide selects trailing search', (tester) async {
    await pumpApp(tester, const SearchGuideApp());
    await tester.tap(find.byType(LiquidSearchPill));
    await tester.pumpAndSettle();
    final dock = tester.widget<LiquidDock>(find.byType(LiquidDock));
    expect(dock.controller!.trailingSelected, isTrue);
  });

  testWidgets('keyboard guide keeps the query after submit unfocus', (
    tester,
  ) async {
    await pumpApp(tester, const KeyboardGuideApp());
    await tester.tap(find.byType(LiquidSearchPill));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'harbor');
    await tester.pump();
    expect(find.text('Results for harbor'), findsOneWidget);
  });

  testWidgets('stacked keyboard guide builds the overlay dock', (tester) async {
    await pumpApp(tester, const StackedKeyboardApp());
    expect(find.byType(LiquidDock), findsOneWidget);
    expect(find.byType(LiquidSearchPill), findsOneWidget);
  });

  testWidgets('media guide toggles playback', (tester) async {
    await pumpApp(tester, const MediaGuideApp());
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pumpAndSettle();
    expect(find.text('Playing Evening session'), findsOneWidget);
  });

  testWidgets('artwork color guide builds a plain media accessory', (
    tester,
  ) async {
    await pumpApp(tester, const ArtworkColorsApp());
    expect(find.text('Evening session'), findsOneWidget);
    expect(
      tester.widget<LiquidDock>(find.byType(LiquidDock)).style,
      LiquidDockStyle.plain,
    );
  });

  testWidgets('progress guide advances the upload', (tester) async {
    await pumpApp(tester, const ProgressGuideApp());
    expect(find.text('Uploading rehearsal'), findsOneWidget);
    await tester.tap(find.text('Advance upload'));
    await tester.pump();
    expect(find.text('52%'), findsWidgets);
  });

  testWidgets('summary guide hides the accessory when tasks finish', (
    tester,
  ) async {
    await pumpApp(tester, const SummaryTasksApp());
    expect(find.text('3 tasks running'), findsOneWidget);
    await tester.tap(find.byTooltip('Finish Export mix'));
    await tester.pump();
    expect(find.text('2 tasks running'), findsOneWidget);
  });

  testWidgets('custom accessory guide reads minimized state', (tester) async {
    await pumpApp(tester, const CustomAccessoryApp());
    expect(find.text('Recording'), findsOneWidget);
  });

  testWidgets(
    'custom Now Playing bar scrolls an overflowing title while paused',
    (tester) async {
      await pumpApp(tester, const CustomNowPlayingApp());
      expect(find.byType(LiquidAccessoryScrollingText), findsOneWidget);
      expect(find.text('North hall'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Evening session from the north hall archive'),
        findsOneWidget,
      );
      expect(find.text('Paused'), findsOneWidget);
      final start = tester
          .getTopLeft(
            find.text('Evening session from the north hall archive').first,
          )
          .dx;

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1600));
      expect(
        tester
            .getTopLeft(
              find.text('Evening session from the north hall archive').first,
            )
            .dx,
        lessThan(start),
      );

      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      expect(find.text('Playing archive session'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(find.text('Paused'), findsOneWidget);
    },
  );

  testWidgets('responsive guide labels a phone width', (tester) async {
    await pumpApp(tester, const ResponsiveGuideApp());
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('migration guide keeps a single dock', (tester) async {
    await pumpApp(tester, const MigrationGuideApp());
    expect(find.byType(LiquidDock), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsOneWidget);
  });
}
