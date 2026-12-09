import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_motion.dart';
import '../models/match_model.dart';
import '../models/commentary_model.dart';
import '../data/mock_cricket_data.dart';
import '../widgets/ball_badge.dart';
import '../widgets/animated_ball_strip.dart';
import '../widgets/live_pulse_dot.dart';
import '../widgets/run_rate_chart.dart';
import '../widgets/wagon_wheel.dart';
import '../widgets/win_prob_bar.dart';
import '../widgets/animated_odometer_text.dart';
import '../services/live_score_provider.dart';

class MatchCenterScreen extends StatefulWidget {
  final MatchModel? match;
  final VoidCallback? onMinimize;
  final bool enableHero;

  const MatchCenterScreen({
    super.key,
    this.match,
    this.onMinimize,
    this.enableHero = true,
  });

  @override
  State<MatchCenterScreen> createState() => _MatchCenterScreenState();
}

class _MatchCenterScreenState extends State<MatchCenterScreen>
    with TickerProviderStateMixin {
  int _selectedSubTab = 0;
  final List<String> _subTabs = [
    'Live Commentary',
    'Scorecard',
    'Wagon Wheel',
    'Highlights',
    'Lineups',
  ];

  int _commentaryFilter = 0; // 0: All, 1: Wickets, 2: Boundaries

  double _roarCount = 14.2;
  bool _roarVoted = false;
  double _chaseCount = 29.8;
  bool _chaseVoted = false;

  late final ScrollController _scrollController;
  late final AnimationController _bodyRevealController;
  late final AnimationController _momentFlashController;
  double _scrollOffset = 0.0;

  String? _lastObservedOvers;
  String? _activeFlashOutcome; // '4', '6', or 'W'

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _bodyRevealController = AnimationController(
      vsync: this,
      duration: AppMotion.durationBodyReveal,
    );
    _momentFlashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    Future.delayed(AppMotion.durationBodyDelay, () {
      if (mounted) _bodyRevealController.forward();
    });
  }

  void _triggerMomentFlash(String outcome) {
    _activeFlashOutcome = outcome;
    _momentFlashController.forward(from: 0.0);
  }

  void _onScroll() {
    if (mounted) {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _bodyRevealController.dispose();
    _momentFlashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    LiveScoreProvider? provider;
    try {
      provider = LiveScoreScope.of(context);
    } catch (_) {
      provider = null;
    }

    final MatchModel match = (provider != null &&
            (widget.match == null || widget.match!.id == provider.liveMatch.id))
        ? provider.liveMatch
        : (widget.match ?? MockCricketData.liveFinalMatch);

    if (_lastObservedOvers == null) {
      _lastObservedOvers = match.team1Overs;
    } else if (_lastObservedOvers != match.team1Overs) {
      _lastObservedOvers = match.team1Overs;
      final latest = provider?.commentaryFeed.isNotEmpty == true
          ? provider!.commentaryFeed.first
          : null;
      if (latest != null) {
        if (latest.isWicket) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _triggerMomentFlash('W');
          });
        } else if (latest.outcome == '6' || latest.outcome == '4') {
          final outcome = latest.outcome;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _triggerMomentFlash(outcome);
          });
        }
      }
    }

    final stickyProgress = ((_scrollOffset - 100) / 40).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null && details.primaryVelocity! > 250) {
            widget.onMinimize?.call();
          }
        },
        child: Stack(
          children: [
            // Scrollable Match Centre Content
            ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 80, 16, 110),
              children: [
                // Live Match Broadcast Header with Hero
                _buildBroadcastHeader(match),
                const SizedBox(height: 14),

                // Body Reveal: Subtabs + Content
                AnimatedBuilder(
                  animation: _bodyRevealController,
                  builder: (context, child) {
                    final t = _bodyRevealController.value;
                    return Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1.0 - t)),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sub-Tab Navigation Bar
                      _buildSubTabSelector(),
                      const SizedBox(height: 14),

                      // Dynamic content based on selected sub-tab with AnimatedSwitcher
                      AnimatedSwitcher(
                        duration: AppMotion.durationMedium,
                        switchInCurve: AppMotion.curveStandard,
                        switchOutCurve: AppMotion.curveStandard,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.04),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey<int>(_selectedSubTab),
                          child: _buildSelectedSubTabContent(match),
                        ),
                      ),

                      const SizedBox(height: 16),
                      // Player of the Match Contenders Card
                      _buildPotmCard(),
                      const SizedBox(height: 16),

                      // Interactive Quick Reactions Bar
                      _buildReactionsBar(),
                    ],
                  ),
                ),
              ],
            ),

            // Collapsible Sticky Scoreboard: Smoothly interpolate past 120px
            if (stickyProgress > 0)
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                right: 16,
                child: Opacity(
                  opacity: stickyProgress,
                  child: Transform.translate(
                    offset: Offset(0, -10 * (1.0 - stickyProgress)),
                    child: _buildStickyCompactHeader(match),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyCompactHeader(MatchModel match) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xF0131C24),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Back/Minimize Icon
              GestureDetector(
                onTap: widget.onMinimize,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primaryContainer,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Live Pulse Dot (animated)
              const LivePulseDot(
                color: AppColors.secondary,
                dotSize: 6,
                margin: EdgeInsets.only(right: 6),
              ),

              // Team 1 Code & Animated Score & Overs
              Text(
                match.team1Code,
                style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 13),
              ),
              const SizedBox(width: 4),
              AnimatedOdometerText(
                text: match.team1Score,
                style: AppTypography.scoreDisplay(color: AppColors.primaryContainer, fontSize: 14),
              ),
              const SizedBox(width: 3),
              Text(
                '(${match.team1Overs})',
                style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontSize: 9),
              ),

              const SizedBox(width: 6),
              Text('v', style: AppTypography.labelSm(color: AppColors.outline, fontSize: 10)),
              const SizedBox(width: 6),

              // Team 2 Code & Score
              Text(
                '${match.team2Code} ${match.team2Score}',
                style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold, fontSize: 11),
              ),

              const Spacer(),

              // CRR / RRR
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'CRR ${match.crr}',
                  style: AppTypography.labelSm(color: AppColors.secondary, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBroadcastHeader(MatchModel match) {
    final headerContent = Material(
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _momentFlashController,
        builder: (context, child) {
          final rawT = _momentFlashController.value;
          final bool isFlashing = _momentFlashController.isAnimating && rawT < 1.0;
          // Bell-curve flash intensity: quick attack, smooth decay
          final double flash = isFlashing
              ? (rawT < 0.2 ? rawT / 0.2 : (1.0 - rawT) / 0.8).clamp(0.0, 1.0)
              : 0.0;
          final bool isWicketFlash = _activeFlashOutcome == 'W';
          final Color flashColor = isWicketFlash
              ? AppColors.errorContainer
              : AppColors.primaryContainer;

          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D1B2A), AppColors.surfaceContainer],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Color.lerp(
                  AppColors.outlineVariant.withValues(alpha: 0.2),
                  flashColor.withValues(alpha: 0.85),
                  flash,
                )!,
                width: 1.0 + 0.8 * flash,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 16,
                ),
                BoxShadow(
                  color: flashColor.withValues(alpha: 0.06 + 0.28 * flash),
                  blurRadius: 24 + 12 * flash,
                  spreadRadius: 2 * flash,
                  offset: const Offset(-4, 0),
                ),
              ],
            ),
            child: child,
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: AppColors.primaryContainer,
                  width: 2.5,
                ),
              ),
            ),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              // Top Drag Handle & Minimize CTA
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: widget.onMinimize,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primaryContainer,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'MINIMIZE',
                            style: AppTypography.labelSm(
                              color: AppColors.primaryContainer,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outline.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Voltage Moment Flash Badge (appears on 4 / 6 / W ticks)
                  AnimatedBuilder(
                    animation: _momentFlashController,
                    builder: (context, _) {
                      final isFlashing =
                          _momentFlashController.isAnimating &&
                          _activeFlashOutcome != null;
                      if (!isFlashing) return const SizedBox(width: 60);
                      final isWicket = _activeFlashOutcome == 'W';
                      final badgeColor = isWicket
                          ? AppColors.errorContainer
                          : AppColors.primaryContainer;
                      final label = isWicket
                          ? 'WICKET!'
                          : _activeFlashOutcome == '6'
                              ? 'MAXIMUM!'
                              : 'FOUR!';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          label,
                          style: AppTypography.labelSm(
                            color: isWicket
                                ? Colors.white
                                : AppColors.onPrimaryContainer,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Event Title & LIVE tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        // Animated live pulse dot replacing static dot
                        const LivePulseDot(
                          color: AppColors.secondary,
                          dotSize: 7,
                          margin: EdgeInsets.only(right: 6),
                        ),
                        Flexible(
                          child: Text(
                            match.tournament,
                            style: AppTypography.labelSm(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            ' • ${match.venue}',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          match.status,
                          style: AppTypography.labelSm(
                            color: AppColors.primaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Main Scoreboard Row: IND vs Target vs AUS
              // Radial lime glow behind Team 1 score via Stack
              Stack(
                children: [
                  // Faint radial lime glow (6% opacity) behind Team 1 column
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 110,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.centerLeft,
                          radius: 1.2,
                          colors: [
                            AppColors.primaryContainer.withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                match.team1Code,
                                style: AppTypography.headlineLg(
                                  color: AppColors.primary,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                          AnimatedOdometerText(
                            text: match.team1Score,
                            style: AppTypography.scoreDisplay(
                              color: AppColors.primaryContainer,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            '(${match.team1Overs})',
                            style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                match.equation,
                                style: AppTypography.labelSm(
                                  color: AppColors.primaryContainer,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text('CRR ${match.crr} • REQ ${match.rrr ?? 9.20}', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontSize: 9)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            match.team2Code,
                            style: AppTypography.headlineLg(
                              color: AppColors.onSurface,
                              fontSize: 18,
                            ),
                          ),
                          Text(match.team2Score, style: AppTypography.headlineMd(color: AppColors.onSurfaceVariant, fontSize: 16)),
                          Text('(${match.team2Overs})', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
          const SizedBox(height: 12),

          // Current Active Batters (live from match telemetry)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              '${match.striker.name}*',
                              style: AppTypography.labelMd(color: AppColors.primaryContainer, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${match.striker.runs} (${match.striker.balls})',
                            style: AppTypography.scoreDisplay(color: AppColors.primary, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SR ${match.striker.strikeRate.toStringAsFixed(1)}',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                          Text(
                            '${match.striker.fours}x4, ${match.striker.sixes}x6',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: AppColors.surfaceContainerHigh,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              match.nonStriker.name,
                              style: AppTypography.labelMd(color: AppColors.onSurface, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${match.nonStriker.runs} (${match.nonStriker.balls})',
                            style: AppTypography.scoreDisplay(color: AppColors.onSurface, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SR ${match.nonStriker.strikeRate.toStringAsFixed(1)}',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                          Text(
                            '${match.nonStriker.fours}x4, ${match.nonStriker.sixes}x6',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Bowler & Recent Over Balls — live telemetry + AnimatedBallStrip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Bowler: ', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                        Flexible(
                          child: Text(
                            match.bowler.name,
                            style: AppTypography.labelMd(color: AppColors.onSurface, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${match.bowler.overs} ov • ${match.bowler.wickets}/${match.bowler.runs} (Econ ${match.bowler.economy.toStringAsFixed(1)})',
                      style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedBallStrip(
                animationKey: ValueKey<String>(match.currentOverBalls.join(',')),
                outcomes: match.currentOverBalls,
                badgeSize: 24,
                spacing: 3,
                staggerMs: 55,
                highlightLast: true,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Win Probability Gauge — now animated
          WinProbBar(
            team1Code: match.team1Code,
            team1Pct: match.winProbTeam1,
            team2Code: match.team2Code,
            team2Pct: match.winProbTeam2,
          ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!widget.enableHero) {
      return headerContent;
    }

    return Hero(
      tag: 'hero_match_card_${match.id}',
      child: headerContent,
    );
  }

  Widget _buildSelectedSubTabContent(MatchModel match) {
    switch (_selectedSubTab) {
      case 0:
        return _buildLiveCommentaryTab(match);
      case 1:
        return _buildScorecardTab(match);
      case 2:
        return _buildWagonWheelTab(match);
      case 3:
        return _buildHighlightsTab();
      default:
        return _buildLineupsTab();
    }
  }

  Widget _buildSubTabSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: List.generate(_subTabs.length, (index) {
            final isSelected = _selectedSubTab == index;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedSubTab = index);
              },
              child: AnimatedContainer(
                duration: AppMotion.durationFast,
                curve: AppMotion.curveStandard,
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryContainer.withValues(alpha: 0.3),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  _subTabs[index],
                  style: AppTypography.labelMd(
                    color: isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildLiveCommentaryTab(MatchModel match) {
    List<CommentaryModel> sourceFeed;
    try {
      sourceFeed = LiveScoreScope.of(context).commentaryFeed;
    } catch (_) {
      sourceFeed = MockCricketData.commentaryList;
    }

    final filteredCommentary = sourceFeed.where((item) {
      if (_commentaryFilter == 1) return item.isWicket;
      if (_commentaryFilter == 2) return item.isBoundary;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Current Over In-Progress Strip (live)
        _buildCurrentOverStrip(match),
        const SizedBox(height: 14),

        // Live Batting & Partnership Micro-Sheet
        _buildPartnershipCard(),
        const SizedBox(height: 14),

        // Commentary Header with Filters
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stream_rounded, size: 18, color: AppColors.primaryContainer),
                const SizedBox(width: 6),
                Text('Live Commentary Feed', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16)),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildFilterChip('All', 0),
                  const SizedBox(width: 4),
                  _buildFilterChip('Wickets', 1),
                  const SizedBox(width: 4),
                  _buildFilterChip('Boundaries', 2),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Commentary Items List
        ...filteredCommentary.map((item) => _buildCommentaryArticle(item)),
      ],
    );
  }

  Widget _buildFilterChip(String label, int filterIndex) {
    final isSelected = _commentaryFilter == filterIndex;
    return GestureDetector(
      onTap: () => setState(() => _commentaryFilter = filterIndex),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm(
            color: isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentOverStrip(MatchModel match) {
    final overLabel = match.team1Overs.replaceAll(' ov', '');
    final initials = match.bowler.name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    int overRuns = 0;
    for (final b in match.currentOverBalls) {
      overRuns += int.tryParse(b) ?? 0;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(initials, style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${match.bowler.name} ',
                                  style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${match.bowler.overs}-${match.bowler.maidens}-${match.bowler.runs}-${match.bowler.wickets}',
                                style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text('Bowling to ', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                              Flexible(
                                child: Text(
                                  match.striker.name,
                                  style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('OVER $overLabel', style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                  Text('$overRuns runs this over', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Current over ticker pills
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('THIS OVER', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                const SizedBox(width: 6),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: AnimatedBallStrip(
                      animationKey: ValueKey<String>(match.currentOverBalls.join(',')),
                      outcomes: match.currentOverBalls,
                      badgeSize: 26,
                      spacing: 6,
                      staggerMs: 60,
                      highlightLast: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Previous Over 18 Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Prev Over 18 (Starc)',
                  style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BallBadge(outcome: '1', size: 20),
                    const SizedBox(width: 3),
                    const BallBadge(outcome: '4', size: 20),
                    const SizedBox(width: 3),
                    const BallBadge(outcome: '0', size: 20),
                    const SizedBox(width: 3),
                    const BallBadge(outcome: 'W', size: 20),
                    const SizedBox(width: 3),
                    const BallBadge(outcome: '6', size: 20),
                    const SizedBox(width: 3),
                    const BallBadge(outcome: '0', size: 20),
                    const SizedBox(width: 6),
                    Text('= 11 runs', style: AppTypography.labelSm(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPartnershipCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('5TH WICKET PARTNERSHIP', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text('34 runs ', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 17)),
                      Text('(16 balls)', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Run Rate', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                  Text('12.75', style: AppTypography.scoreDisplay(color: AppColors.primaryContainer, fontSize: 18)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Virat Kohli: 18 (9b)',
                        style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Hardik Pandya: 16 (7b)',
                        style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    height: 6,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 53,
                          child: Container(color: AppColors.primaryContainer),
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          flex: 47,
                          child: Container(color: AppColors.secondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentaryArticle(CommentaryItem item) {
    if (item.isOverBreak) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          item.overSummary ?? '',
          style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isWicket
              ? AppColors.errorContainer.withValues(alpha: 0.5)
              : item.isBoundary
                  ? AppColors.primaryContainer.withValues(alpha: 0.3)
                  : AppColors.outlineVariant.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left ball number + badge
          Column(
            children: [
              Text(item.ball, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              BallBadge(outcome: item.outcome, size: 30),
            ],
          ),
          const SizedBox(width: 12),

          // Main narrative
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.headline,
                        style: AppTypography.labelMd(
                          color: item.isWicket
                              ? AppColors.error
                              : item.isBoundary
                                  ? AppColors.primaryContainer
                                  : AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.distance != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.distance!,
                          style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ] else if (item.badgeText != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.badgeText!,
                          style: AppTypography.labelSm(color: AppColors.error, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.narrative,
                  style: AppTypography.bodyMd(color: AppColors.onSurface),
                ),
                if (item.speed != null || item.exitVelo != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Speed: ${item.speed ?? "140 km/h"} • Exit Velo: ${item.exitVelo ?? "145 km/h"}',
                    style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                  ),
                ],
                if (item.dismissalDetails != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            item.dismissalDetails!,
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.dismissalStats!,
                          style: AppTypography.labelSm(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPotmCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'PLAYER OF THE MATCH CONTENDERS',
                  style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text('Live Fan Pulse', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 12),
          // Contender 1: Virat Kohli
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surfaceContainerHighest,
                child: Icon(Icons.person, color: AppColors.primaryContainer, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Virat Kohli (IND)', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 14)),
                    Text('78* (49) • 159.2 SR', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('68.4%', style: AppTypography.headlineMd(color: AppColors.primaryContainer, fontSize: 14)),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 70,
                    height: 5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        color: AppColors.surfaceContainerLowest,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: 0.684,
                          child: Container(color: AppColors.primaryContainer),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Contender 2: Glenn Maxwell
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surfaceContainerHighest,
                child: Icon(Icons.person, color: AppColors.secondary, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Glenn Maxwell (AUS)', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 14)),
                    Text('64 (31) & 1/24 (3.0)', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('24.1%', style: AppTypography.headlineMd(color: AppColors.onSurface, fontSize: 14)),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 70,
                    height: 5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        color: AppColors.surfaceContainerLowest,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: 0.241,
                          child: Container(color: AppColors.secondary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReactionsBar() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (!_roarVoted) {
                setState(() {
                  _roarVoted = true;
                  _roarCount += 0.1;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _roarVoted ? AppColors.primaryContainer : AppColors.outlineVariant.withValues(alpha: 0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'MCG Roar ',
                      style: AppTypography.labelMd(color: AppColors.onSurface),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text('${_roarCount.toStringAsFixed(1)}k', style: AppTypography.labelMd(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (!_chaseVoted) {
                setState(() {
                  _chaseVoted = true;
                  _chaseCount += 0.1;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _chaseVoted ? AppColors.primaryContainer : AppColors.outlineVariant.withValues(alpha: 0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('⚡', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Kohli Chase ',
                      style: AppTypography.labelMd(color: AppColors.onSurface),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text('${_chaseCount.toStringAsFixed(1)}k', style: AppTypography.labelMd(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColors.surfaceContainerHigh,
                content: Text('Match link copied to clipboard!', style: AppTypography.bodySm(color: AppColors.primary)),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceContainerHigh,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.share_rounded, color: AppColors.primaryContainer, size: 20),
        ),
      ],
    );
  }

  Widget _buildScorecardTab(MatchModel match) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('INDIA BATTING (CHASE)', style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildScorecardRow('Rohit Sharma (c)', 'c Maxwell b Hazlewood', '24', '14', '3', '1', '171.4'),
              _buildScorecardRow('Virat Kohli', 'not out', '78', '49', '7', '3', '159.2', isHighlight: true),
              _buildScorecardRow('Rishabh Pant (wk)', 'b Cummins', '18', '12', '2', '0', '150.0'),
              _buildScorecardRow('Suryakumar Yadav', 'c Hazlewood b Starc', '36', '19', '3', '2', '189.5'),
              _buildScorecardRow('Hardik Pandya', 'not out', '16', '7', '1', '1', '228.6', isHighlight: true),
              const Divider(color: AppColors.surfaceContainerHigh, height: 20),
              Text('AUSTRALIA BOWLING', style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildBowlingRow('Mitchell Starc', '3.4', '0', '38', '2', '10.36'),
              _buildBowlingRow('Josh Hazlewood', '4.0', '0', '31', '1', '7.75'),
              _buildBowlingRow('Pat Cummins', '3.2', '0', '32', '1', '9.60'),
              _buildBowlingRow('Adam Zampa', '4.0', '0', '42', '0', '10.50'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RunRateChart(
          team1Code: match.team1Code,
          team2Code: match.team2Code,
        ),
      ],
    );
  }

  Widget _buildScorecardRow(String name, String dismissal, String r, String b, String fours, String sixes, String sr, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.labelMd(color: isHighlight ? AppColors.primaryContainer : AppColors.primary, fontWeight: FontWeight.bold)),
                Text(dismissal, style: AppTypography.bodySm(color: AppColors.onSurfaceVariant, fontSize: 10)),
              ],
            ),
          ),
          Expanded(flex: 1, child: Text(r, textAlign: TextAlign.right, style: AppTypography.scoreDisplay(color: AppColors.primary, fontSize: 14))),
          Expanded(flex: 1, child: Text(b, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text(fours, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text(sixes, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 2, child: Text(sr, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildBowlingRow(String name, String o, String m, String r, String w, String econ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(name, style: AppTypography.labelMd(color: AppColors.onSurface))),
          Expanded(flex: 1, child: Text(o, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text(m, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text(r, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text(w, textAlign: TextAlign.right, style: AppTypography.scoreDisplay(color: AppColors.primaryContainer, fontSize: 13))),
          Expanded(flex: 2, child: Text(econ, textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.secondary))),
        ],
      ),
    );
  }

  Widget _buildWagonWheelTab(MatchModel match) {
    return WagonWheel(
      batterName: match.striker.name.toUpperCase(),
      scoreLabel: '${match.striker.runs}* (${match.striker.balls})',
    );
  }

  Widget _buildHighlightsTab() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildHighlightItem('18.2: Kohli 88m Flick Six over long on', 'Match defining moment under immense pressure', '0:45'),
          const Divider(color: AppColors.surfaceContainerHigh),
          _buildHighlightItem('17.6: Mitchell Starc dismisses SKY for 36', 'Crucial caught at deep square leg', '0:38'),
          const Divider(color: AppColors.surfaceContainerHigh),
          _buildHighlightItem('15.3: Kohli fifty reached with boundary', '40-ball half century in final', '0:30'),
        ],
      ),
    );
  }

  Widget _buildHighlightItem(String title, String desc, String duration) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.play_circle_fill_rounded, size: 28, color: AppColors.primaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold)),
                Text(desc, style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          Text(duration, style: AppTypography.labelSm(color: AppColors.secondary)),
        ],
      ),
    );
  }

  Widget _buildLineupsTab() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('INDIA PLAYING XI', style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Rohit Sharma (c), Yashasvi Jaiswal, Virat Kohli, Suryakumar Yadav, Rishabh Pant (wk), Hardik Pandya, Ravindra Jadeja, Axar Patel, Kuldeep Yadav, Arshdeep Singh, Jasprit Bumrah',
              style: AppTypography.bodySm(color: AppColors.onSurface)),
          const SizedBox(height: 14),
          Text('AUSTRALIA PLAYING XI', style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Travis Head, David Warner, Mitchell Marsh (c), Glenn Maxwell, Marcus Stoinis, Tim David, Matthew Wade (wk), Pat Cummins, Mitchell Starc, Adam Zampa, Josh Hazlewood',
              style: AppTypography.bodySm(color: AppColors.onSurface)),
        ],
      ),
    );
  }
}
