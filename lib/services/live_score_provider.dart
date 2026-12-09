import 'dart:async';
import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../models/commentary_model.dart';
import '../data/mock_cricket_data.dart';

/// Mock Data Provider that simulates live match telemetry every 5 seconds.
/// Drives the Live Score Ticker Odometer, live commentary feed, and win probability updates.
class LiveScoreProvider extends ChangeNotifier {
  Timer? _timer;
  int _tickIndex = 0;

  late MatchModel _currentMatch;
  late List<CommentaryModel> _commentaryFeed;

  // Pre-configured sequence of realistic live ball ticks
  static final List<_TickSnapshot> _simulationTicks = [
    _TickSnapshot(
      team1Score: '178/4',
      team1Overs: '18.2 ov',
      equation: 'India need 5 runs in 10 balls',
      winProb1: 94.0,
      winProb2: 6.0,
      currentOverBalls: ['2', '6', '•', '•', '•', '•'],
      strikerName: 'V. Kohli',
      strikerRuns: 78,
      strikerBalls: 49,
      nonStrikerName: 'H. Pandya',
      nonStrikerRuns: 16,
      nonStrikerBalls: 7,
      bowlerOvers: '3.2',
      bowlerRuns: 32,
      bowlerWickets: 1,
      latestCommentary: CommentaryModel(
        id: 'comm_18_2',
        overNumber: '18.2',
        ballNumber: 2,
        outcome: '•',
        runs: 0,
        striker: 'Virat Kohli',
        bowler: 'Pat Cummins',
        narrative: 'Short of length outside off, steered straight to backward point. No run.',
        timestamp: 'Just now',
      ),
    ),
    _TickSnapshot(
      team1Score: '179/4',
      team1Overs: '18.3 ov',
      equation: 'India need 4 runs in 9 balls',
      winProb1: 96.0,
      winProb2: 4.0,
      currentOverBalls: ['2', '6', '•', '1', '•', '•'],
      strikerName: 'H. Pandya',
      strikerRuns: 16,
      strikerBalls: 7,
      nonStrikerName: 'V. Kohli',
      nonStrikerRuns: 79,
      nonStrikerBalls: 50,
      bowlerOvers: '3.3',
      bowlerRuns: 33,
      bowlerWickets: 1,
      latestCommentary: CommentaryModel(
        id: 'comm_18_3',
        overNumber: '18.3',
        ballNumber: 3,
        outcome: '1',
        runs: 1,
        striker: 'Virat Kohli',
        bowler: 'Pat Cummins',
        narrative: 'Tapped with soft hands towards mid-on! Kohli scampers through for a quick single.',
        speed: '141.8 km/h',
        timestamp: 'Just now',
      ),
    ),
    _TickSnapshot(
      team1Score: '183/4',
      team1Overs: '18.4 ov',
      equation: 'Scores Level! 1 run to win in 8 balls',
      winProb1: 99.0,
      winProb2: 1.0,
      currentOverBalls: ['2', '6', '•', '1', '4', '•'],
      strikerName: 'H. Pandya',
      strikerRuns: 20,
      strikerBalls: 8,
      nonStrikerName: 'V. Kohli',
      nonStrikerRuns: 79,
      nonStrikerBalls: 50,
      bowlerOvers: '3.4',
      bowlerRuns: 37,
      bowlerWickets: 1,
      latestCommentary: CommentaryModel(
        id: 'comm_18_4',
        overNumber: '18.4',
        ballNumber: 4,
        outcome: '4',
        runs: 4,
        isBoundary: true,
        striker: 'Hardik Pandya',
        bowler: 'Pat Cummins',
        narrative: 'FOUR! Slashed hard past backward point! Lightning outfield and it races to the fence!',
        speed: '144.2 km/h',
        exitVelo: '148.5 km/h',
        timestamp: 'Just now',
      ),
    ),
    _TickSnapshot(
      team1Score: '183/5',
      team1Overs: '18.5 ov',
      equation: '1 run needed in 7 balls',
      winProb1: 97.0,
      winProb2: 3.0,
      currentOverBalls: ['2', '6', '•', '1', '4', 'W'],
      strikerName: 'R. Jadeja',
      strikerRuns: 0,
      strikerBalls: 0,
      nonStrikerName: 'V. Kohli',
      nonStrikerRuns: 79,
      nonStrikerBalls: 50,
      bowlerOvers: '3.5',
      bowlerRuns: 37,
      bowlerWickets: 2,
      latestCommentary: CommentaryModel(
        id: 'comm_18_5',
        overNumber: '18.5',
        ballNumber: 5,
        outcome: 'W',
        runs: 0,
        isWicket: true,
        badgeText: 'CAUGHT',
        striker: 'Hardik Pandya',
        bowler: 'Pat Cummins',
        narrative: 'OUT! Slower bouncer, Pandya pulls but miscues it straight to deep mid-wicket! MCG is stunned!',
        dismissalDetails: 'c Maxwell b Cummins 20 (8b 2x4 1x6)',
        dismissalStats: 'Partnership 39 (18b)',
        speed: '122.4 km/h',
        timestamp: 'Just now',
      ),
    ),
    _TickSnapshot(
      team1Score: '184/5',
      team1Overs: '18.6 ov',
      equation: 'India WIN the ICC T20 World Cup 2026 by 5 wickets!',
      winProb1: 100.0,
      winProb2: 0.0,
      currentOverBalls: ['2', '6', '•', '1', '4', 'W'],
      strikerName: 'R. Jadeja',
      strikerRuns: 1,
      strikerBalls: 1,
      nonStrikerName: 'V. Kohli',
      nonStrikerRuns: 79,
      nonStrikerBalls: 50,
      bowlerOvers: '4.0',
      bowlerRuns: 38,
      bowlerWickets: 2,
      latestCommentary: CommentaryModel(
        id: 'comm_18_6',
        overNumber: '18.6',
        ballNumber: 6,
        outcome: '1',
        runs: 1,
        striker: 'Ravindra Jadeja',
        bowler: 'Pat Cummins',
        narrative: 'HE HAS PUSHED IT INTO THE GAP! JADEJA RUNS FOR HIS LIFE AND INDIA HAVE WON THE WORLD CUP!',
        speed: '139.5 km/h',
        timestamp: 'Just now',
      ),
    ),
  ];

  LiveScoreProvider({bool autoStart = true}) {
    _currentMatch = MockCricketData.liveFinalMatch;
    _commentaryFeed = List.from(MockCricketData.commentaryList);
    if (autoStart) {
      startSimulation();
    }
  }

  MatchModel get liveMatch => _currentMatch;
  List<CommentaryModel> get commentaryFeed => _commentaryFeed;
  int get tickIndex => _tickIndex;
  bool get isRunning => _timer != null && _timer!.isActive;

  void startSimulation() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => tickNow());
  }

  void stopSimulation() {
    _timer?.cancel();
    _timer = null;
  }

  void tickNow() {
    _tickIndex = (_tickIndex + 1) % _simulationTicks.length;
    final snap = _simulationTicks[_tickIndex];

    _currentMatch = _currentMatch.copyWith(
      team1Score: snap.team1Score,
      team1Overs: snap.team1Overs,
      equation: snap.equation,
      winProbTeam1: snap.winProb1,
      winProbTeam2: snap.winProb2,
      currentOverBalls: snap.currentOverBalls,
      striker: BatterModel(
        name: snap.strikerName,
        runs: snap.strikerRuns,
        balls: snap.strikerBalls,
        fours: snap.strikerRuns ~/ 15,
        sixes: snap.strikerRuns ~/ 25,
        strikeRate: (snap.strikerRuns / (snap.strikerBalls == 0 ? 1 : snap.strikerBalls)) * 100,
        isOnStrike: true,
      ),
      nonStriker: BatterModel(
        name: snap.nonStrikerName,
        runs: snap.nonStrikerRuns,
        balls: snap.nonStrikerBalls,
        fours: 2,
        sixes: 1,
        strikeRate: 158.0,
        isOnStrike: false,
      ),
      bowler: BowlerModel(
        name: 'Pat Cummins',
        overs: snap.bowlerOvers,
        maidens: 0,
        runs: snap.bowlerRuns,
        wickets: snap.bowlerWickets,
        economy: 9.5,
      ),
    );

    // Insert new commentary at the top if it's new
    if (!_commentaryFeed.any((c) => c.id == snap.latestCommentary.id)) {
      _commentaryFeed.insert(0, snap.latestCommentary);
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class _TickSnapshot {
  final String team1Score;
  final String team1Overs;
  final String equation;
  final double winProb1;
  final double winProb2;
  final List<String> currentOverBalls;
  final String strikerName;
  final int strikerRuns;
  final int strikerBalls;
  final String nonStrikerName;
  final int nonStrikerRuns;
  final int nonStrikerBalls;
  final String bowlerOvers;
  final int bowlerRuns;
  final int bowlerWickets;
  final CommentaryModel latestCommentary;

  const _TickSnapshot({
    required this.team1Score,
    required this.team1Overs,
    required this.equation,
    required this.winProb1,
    required this.winProb2,
    required this.currentOverBalls,
    required this.strikerName,
    required this.strikerRuns,
    required this.strikerBalls,
    required this.nonStrikerName,
    required this.nonStrikerRuns,
    required this.nonStrikerBalls,
    required this.bowlerOvers,
    required this.bowlerRuns,
    required this.bowlerWickets,
    required this.latestCommentary,
  });
}

/// InheritedWidget scope for providing [LiveScoreProvider] down the widget tree.
class LiveScoreScope extends InheritedNotifier<LiveScoreProvider> {
  const LiveScoreScope({
    super.key,
    required LiveScoreProvider provider,
    required super.child,
  }) : super(notifier: provider);

  static LiveScoreProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LiveScoreScope>();
    assert(scope != null, 'No LiveScoreScope found in context');
    return scope!.notifier!;
  }
}
