import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'theme/app_motion.dart';
import 'models/match_model.dart';
import 'data/mock_cricket_data.dart';
import 'services/live_score_provider.dart';
import 'widgets/app_header.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/mini_scorecard.dart';
import 'screens/live_matches_screen.dart';
import 'screens/standings_screen.dart';
import 'screens/fixtures_screen.dart';
import 'screens/player_stats_screen.dart';
import 'screens/match_center_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late int _currentTabIndex;
  late int _previousTabIndex;
  double _slideDirection = 1.0; // +1.0 for right, -1.0 for left

  late final AnimationController _tabTransitionController;
  late final Animation<double> _tabTransitionAnimation;

  late final AnimationController _miniDockController;
  late final Animation<double> _miniDockAnimation;

  bool _isMiniScorecardVisible = false;
  final Map<int, double> _tabScrollOffsets = {};
  MatchModel? _selectedMatch;

  @override
  void initState() {
    super.initState();
    _currentTabIndex = widget.initialIndex;
    _previousTabIndex = widget.initialIndex;

    // Directional Shared X-Axis Tab Transition Controller (220ms, curveStandard)
    _tabTransitionController = AnimationController(
      vsync: this,
      duration: AppMotion.durationTabSlide,
      value: 1.0,
    );
    _tabTransitionAnimation = CurvedAnimation(
      parent: _tabTransitionController,
      curve: AppMotion.curveStandard,
    );

    // Mini-Scorecard Dock Spring Animation Controller (280ms, curveSpring)
    _miniDockController = AnimationController(
      vsync: this,
      duration: AppMotion.durationMiniDock,
    );
    _miniDockAnimation = CurvedAnimation(
      parent: _miniDockController,
      curve: AppMotion.curveSpring,
    );
  }

  @override
  void dispose() {
    _tabTransitionController.dispose();
    _miniDockController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentTabIndex == index) return;

    setState(() {
      _previousTabIndex = _currentTabIndex;
      _slideDirection = index > _previousTabIndex ? 1.0 : -1.0;
      _currentTabIndex = index;
    });

    _tabTransitionController.forward(from: 0.0);
  }

  Future<void> _openMatchCenter([MatchModel? match]) async {
    // Temporarily hide docked mini-scorecard during full expansion
    if (_isMiniScorecardVisible) {
      setState(() {
        _isMiniScorecardVisible = false;
      });
    }

    final selectedMatch = match ?? LiveScoreScope.of(context).liveMatch;
    if (mounted) {
      setState(() {
        _selectedMatch = selectedMatch;
      });
    }

    final result = await Navigator.of(context).push<String>(
      PageRouteBuilder<String>(
        transitionDuration: AppMotion.durationHero, // 320ms shared element
        reverseTransitionDuration: AppMotion.durationMiniDock, // 280ms
        pageBuilder: (context, animation, secondaryAnimation) {
          return MatchCenterScreen(
            match: selectedMatch,
            onMinimize: () {
              Navigator.of(context).pop('minimize');
            },
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: AppMotion.curveStandard,
            ),
            child: child,
          );
        },
      ),
    );

    if (result == 'minimize' && mounted) {
      setState(() {
        _isMiniScorecardVisible = true;
      });
      _miniDockController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveMatch = LiveScoreScope.of(context).liveMatch;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    const navBarHeight = 56.0;
    const navBarBottomMargin = 12.0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(
            children: [
              // Directional Shared X-Axis Screen Transition with State Preservation
              AnimatedBuilder(
                animation: _tabTransitionAnimation,
                builder: (context, child) {
                  final t = _tabTransitionAnimation.value;
                  // Slide from +24px (moving right) or -24px (moving left) to 0px
                  final double dx = (1.0 - t) * 24.0 * _slideDirection;
                  final double opacity = t.clamp(0.0, 1.0);

                  return Opacity(
                    opacity: opacity,
                    child: Transform.translate(
                      offset: Offset(dx, 0.0),
                      child: child,
                    ),
                  );
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.axis == Axis.vertical) {
                      final offset = notification.metrics.pixels;
                      final prev = _tabScrollOffsets[_currentTabIndex] ?? 0.0;
                      if ((offset - prev).abs() > 1.5 ||
                          (offset <= 0 && prev > 0)) {
                        setState(() {
                          _tabScrollOffsets[_currentTabIndex] =
                              offset.clamp(0.0, 200.0);
                        });
                      }
                    }
                    return false;
                  },
                  child: IndexedStack(
                    index: _currentTabIndex,
                    children: [
                      // Tab 0: Live Matches
                      LiveMatchesScreen(
                        onNavigateToTab: _onTabSelected,
                        onOpenMatchCenter: _openMatchCenter,
                      ),
                      // Tab 1: Match Center
                      MatchCenterScreen(
                        match: _selectedMatch ?? liveMatch,
                        enableHero: false,
                        onMinimize: () {
                          setState(() {
                            _isMiniScorecardVisible = true;
                          });
                          _miniDockController.forward(from: 0.0);
                          _onTabSelected(0);
                        },
                      ),
                      // Tab 2: Standings
                      const StandingsScreen(),
                      // Tab 3: Fixtures
                      FixturesScreen(
                        onOpenMatchCenter: (fixture) {
                          _openMatchCenter(MockCricketData.matchForFixture(fixture));
                        },
                      ),
                      // Tab 4: Series / Stats
                      const PlayerStatsScreen(),
                    ],
                  ),
                ),
              ),

              // Persistent Floating Top Header with scroll-aware blur
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                right: 16,
                child: AppHeader(
                  scrollOffset: _tabScrollOffsets[_currentTabIndex] ?? 0.0,
                ),
              ),

              // Persistent Floating Mini-Scorecard (Anchored 8px above Bottom Nav Bar)
              if (_isMiniScorecardVisible && _currentTabIndex != 1)
                Positioned(
                  bottom: bottomInset + navBarBottomMargin + navBarHeight + 8,
                  left: 16,
                  right: 16,
                  child: AnimatedBuilder(
                    animation: _miniDockAnimation,
                    builder: (context, child) {
                      final t = _miniDockAnimation.value;
                      // Spring entrance slide from +24px and scale from 0.95 to 1.0
                      final double dy = (1.0 - t) * 24.0;
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: Transform.scale(
                          scale: 0.95 + (0.05 * t),
                          child: Opacity(
                            opacity: t.clamp(0.0, 1.0),
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: MiniScorecard(
                      match: _selectedMatch ?? liveMatch,
                      onExpand: () => _openMatchCenter(_selectedMatch ?? liveMatch),
                      onDismiss: () {
                        setState(() {
                          _isMiniScorecardVisible = false;
                        });
                      },
                    ),
                  ),
                ),

              // Floating Bottom Navigation Bar with Active Sliding Pill Indicator
              Positioned(
                bottom: bottomInset + navBarBottomMargin,
                left: 16,
                right: 16,
                child: BottomNavBar(
                  currentIndex: _currentTabIndex,
                  onTap: _onTabSelected,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
