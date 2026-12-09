import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velocity_app/main.dart';
import 'package:velocity_app/services/live_score_provider.dart';
import 'package:velocity_app/widgets/mini_scorecard.dart';
import 'package:velocity_app/widgets/animated_odometer_text.dart';

void main() {
  testWidgets('Voltage Cricket Complete Navigation & Micro-Animations Test',
      (WidgetTester tester) async {
    // Set mobile viewport
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Create a manual controller provider without periodic auto-tick so test clock is deterministic
    final scoreProvider = LiveScoreProvider(autoStart: false);

    // Build our app and trigger a frame.
    await tester.pumpWidget(VoltageCricketApp(scoreProvider: scoreProvider));
    await tester.pumpAndSettle();

    // 1. Verify Voltage branding and initial Live Matches content
    expect(find.text('VOLTAGE'), findsOneWidget);
    expect(find.text('T20 WORLD CUP • FINAL'), findsOneWidget);
    expect(find.text('IND'), findsWidgets);
    expect(find.text('AUS'), findsWidgets);
    expect(find.text('LIVE'), findsWidgets);

    // 2. Test Live Score Odometer Ticker
    final initialScore = scoreProvider.liveMatch.team1Score;
    expect(find.byType(AnimatedOdometerText), findsWidgets);
    scoreProvider.tickNow();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 150));
    expect(scoreProvider.liveMatch.team1Score != initialScore, isTrue);

    // 3. Test Shared Element (Hero) Expansion from Live Card to Match Centre
    final matchCenterCta = find.text('Match Center');
    expect(matchCenterCta, findsOneWidget);
    await tester.tap(matchCenterCta);
    await tester.pumpAndSettle();

    // Verify Match Centre content & subtabs are revealed
    expect(find.text('Live Commentary Feed'), findsOneWidget);
    expect(find.text('MINIMIZE'), findsOneWidget);

    // 4. Test Match Centre -> Mini-Scorecard Dock Persistence
    await tester.tap(find.text('MINIMIZE'));
    await tester.pumpAndSettle();

    // Verify Mini-Scorecard is docked and visible above bottom bar
    expect(find.byType(MiniScorecard), findsOneWidget);

    // 5. Test Cross-Tab Persistence: Switch to Standings (TABLE)
    await tester.tap(find.byIcon(Icons.leaderboard_rounded));
    await tester.pumpAndSettle();
    expect(find.text('LIVE TABLE'), findsOneWidget);
    // Mini-Scorecard must remain visible across tabs
    expect(find.byType(MiniScorecard), findsOneWidget);

    // 6. Test Cross-Tab Persistence: Switch to Fixtures (FIXTURES)
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    // Mini-Scorecard must remain visible on Fixtures tab
    expect(find.byType(MiniScorecard), findsOneWidget);

    // 7. Test Fixtures Filter Switching
    await tester.tap(find.text('Upcoming'));
    await tester.pumpAndSettle();

    // 8. Test Cross-Tab Persistence: Switch to Stats (STATS)
    await tester.tap(find.byIcon(Icons.insights_rounded));
    await tester.pumpAndSettle();
    expect(find.text('TOURNAMENT TOP RUN-SCORER'), findsOneWidget);
    expect(find.byType(MiniScorecard), findsOneWidget);

    // 9. Test Re-Expansion: Tapping Mini-Scorecard opens Match Centre again
    await tester.tap(find.byType(MiniScorecard));
    await tester.pumpAndSettle();
    expect(find.text('Live Commentary Feed'), findsOneWidget);

    // 10. Minimize again and test horizontal dismiss
    await tester.tap(find.text('MINIMIZE'));
    await tester.pumpAndSettle();
    expect(find.byType(MiniScorecard), findsOneWidget);

    // Dismiss Mini-Scorecard via close button
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byType(MiniScorecard), findsNothing);

    // 11. Test direct bottom nav tap to MATCH (Tab 1)
    await tester.tap(find.byIcon(Icons.sports_cricket_rounded));
    await tester.pumpAndSettle();
    expect(find.text('MATCH'), findsOneWidget);
    expect(find.text('Live Commentary Feed'), findsOneWidget);

    // 12. Test bottom nav tap back to LIVE (Tab 0)
    await tester.tap(find.byIcon(Icons.sensors_rounded));
    await tester.pumpAndSettle();
    expect(find.text('T20 WORLD CUP • FINAL'), findsOneWidget);
  });
}
