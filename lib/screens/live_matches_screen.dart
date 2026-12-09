import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';
import '../models/match_model.dart';
import '../data/mock_cricket_data.dart';
import '../widgets/ball_badge.dart';
import '../widgets/live_pulse_dot.dart';
import '../widgets/animated_odometer_text.dart';
import '../services/live_score_provider.dart';

class LiveMatchesScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  final ValueChanged<MatchModel>? onOpenMatchCenter;

  const LiveMatchesScreen({
    super.key,
    this.onNavigateToTab,
    this.onOpenMatchCenter,
  });

  @override
  State<LiveMatchesScreen> createState() => _LiveMatchesScreenState();
}

class _LiveMatchesScreenState extends State<LiveMatchesScreen> {
  int _selectedCategoryIndex = 0;
  final List<String> _categories = [
    'All Matches',
    'Live (2)',
    'T20 World Cup',
    'IPL',
    'Upcoming',
    'Recent',
  ];

  final GlobalKey _pillRowKey = GlobalKey();
  late final List<GlobalKey> _pillKeys = List.generate(
    _categories.length,
    (_) => GlobalKey(),
  );
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  void _updateIndicator() {
    final rowCtx = _pillRowKey.currentContext;
    final pillCtx = _pillKeys[_selectedCategoryIndex].currentContext;
    if (rowCtx == null || pillCtx == null) return;
    final rowBox = rowCtx.findRenderObject() as RenderBox?;
    final pillBox = pillCtx.findRenderObject() as RenderBox?;
    if (rowBox == null || pillBox == null) return;

    final offset = pillBox.localToGlobal(Offset.zero, ancestor: rowBox);
    if (!mounted) return;
    setState(() {
      _indicatorLeft = offset.dx;
      _indicatorWidth = pillBox.size.width;
    });
  }

  bool _cskReminder = false;
  String? _votedCandidate;
  double _kohliPct = 72;
  double _cumminsPct = 28;

  @override
  Widget build(BuildContext context) {
    final liveFinalMatch = LiveScoreScope.of(context).liveMatch;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 90, 16, 110),
      children: [
        // Category Pills Scroller
        _buildCategoryPills(),
        const SizedBox(height: 16),

        // Hero Match Card: ICC T20 World Cup Final
        _buildHeroMatchCard(liveFinalMatch),
        const SizedBox(height: 16),

        // Second Live Match Card: SA vs PAK
        _buildSecondLiveCard(MockCricketData.allMatches[1]),
        const SizedBox(height: 16),

        // Completed Match Card: ENG vs NZ
        _buildResultCard(MockCricketData.allMatches[2]),
        const SizedBox(height: 16),

        // Upcoming Match Notice Card: CSK vs MI
        _buildUpcomingCard(),
        const SizedBox(height: 20),

        // Trending Pulse & Highlights Section
        _buildTrendingSection(),
        const SizedBox(height: 16),

        // Milestone Watch Card
        _buildMilestoneCard(),
        const SizedBox(height: 16),

        // Match Impact Voting Card
        _buildVotingCard(),
      ],
    );
  }

  Widget _buildCategoryPills() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
        ),
        child: Stack(
          children: [
            if (_indicatorWidth > 0)
              AnimatedPositioned(
                duration: AppMotion.durationMedium,
                curve: AppMotion.curveStandard,
                left: _indicatorLeft,
                top: 0,
                bottom: 0,
                width: _indicatorWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryContainer.withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            Row(
              key: _pillRowKey,
              children: List.generate(_categories.length, (index) {
                final isSelected = _selectedCategoryIndex == index;
                final isLive = index == 1;

                return GestureDetector(
                  key: _pillKeys[index],
                  onTap: () {
                    setState(() => _selectedCategoryIndex = index);
                    WidgetsBinding.instance
                        .addPostFrameCallback((_) => _updateIndicator());
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        if (isLive) ...[
                          LivePulseDot(
                            color: isSelected
                                ? AppColors.onPrimaryContainer
                                : AppColors.secondary,
                            dotSize: 6,
                            margin: const EdgeInsets.only(right: 6),
                          ),
                        ],
                        AnimatedDefaultTextStyle(
                          duration: AppMotion.durationFast,
                          style: AppTypography.labelMd(
                            color: isSelected
                                ? AppColors.onPrimaryContainer
                                : AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                          child: Text(_categories[index]),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroMatchCard(MatchModel match) {
    return GestureDetector(
      onTap: () {
        if (widget.onOpenMatchCenter != null) {
          widget.onOpenMatchCenter!(match);
        } else if (widget.onNavigateToTab != null) {
          widget.onNavigateToTab!(1);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Hero(
        tag: 'hero_match_card_${match.id}',
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryContainer.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: AppColors.primaryContainer.withValues(alpha: 0.08),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'T20 WORLD CUP • FINAL',
                      style: AppTypography.labelSm(
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const LivePulseDot(
                            color: AppColors.secondary,
                            dotSize: 6,
                            margin: EdgeInsets.only(right: 5),
                          ),
                          Text(
                            'LIVE',
                            style: AppTypography.labelSm(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Team 1: IND (Chasing)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          match.team1Code,
                          style: AppTypography.headlineLg(
                            color: AppColors.primary,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryContainer.withValues(alpha: 0.8),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        AnimatedOdometerText(
                          text: match.team1Score,
                          style: AppTypography.scoreDisplay(
                            color: AppColors.primary,
                            fontSize: 26,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${match.team1Overs})',
                          style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Team 2: AUS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      match.team2Code,
                      style: AppTypography.headlineLg(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 20,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          match.team2Score,
                          style: AppTypography.scoreDisplay(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${match.team2Overs})',
                          style: AppTypography.bodySm(color: AppColors.outline),
                        ),
                      ],
                    ),
                  ],
                ),
          const SizedBox(height: 12),

          // Target Equation Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTypography.labelMd(color: AppColors.onSurface),
                      children: [
                        const TextSpan(text: 'India need '),
                        TextSpan(
                          text: '5 runs',
                          style: TextStyle(
                            color: AppColors.primaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const TextSpan(text: ' in 10 balls'),
                      ],
                    ),
                  ),
                ),
                Text(
                  'Target: 175',
                  style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Recent Balls Ticker + Key Players
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: const [
                      BallBadge(outcome: '1', size: 24),
                      SizedBox(width: 4),
                      BallBadge(outcome: '4', size: 24),
                      SizedBox(width: 4),
                      BallBadge(outcome: '0', size: 24),
                      SizedBox(width: 4),
                      BallBadge(outcome: 'W', size: 24),
                      SizedBox(width: 4),
                      BallBadge(outcome: '6', size: 24),
                      SizedBox(width: 4),
                      BallBadge(outcome: '2', size: 24),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Text('V. Kohli ', style: AppTypography.labelSm(color: AppColors.onSurface)),
                      Text('68*', style: AppTypography.labelMd(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      Text('P. Cummins ', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                      Text('2/29', style: AppTypography.labelMd(color: AppColors.onSurface, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Match Center Link CTA
          Center(
            child: TextButton.icon(
              onPressed: () {
                if (widget.onOpenMatchCenter != null) {
                  widget.onOpenMatchCenter!(match);
                } else if (widget.onNavigateToTab != null) {
                  widget.onNavigateToTab!(1); // Go to Match Center tab
                }
              },
              icon: Text(
                'Match Center',
                style: AppTypography.labelMd(
                  color: AppColors.primaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              label: const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.primaryContainer,
              ),
            ),
          ),
        ],
      ),
    ),
    ),
    ),
    );
  }

  Widget _buildSecondLiveCard(MatchModel match) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('LIVE', style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                    Flexible(
                      child: Text(' • 2nd ODI • Centurion',
                          style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'D/L Active',
                  style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // PAK
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PAK', style: AppTypography.headlineMd(color: AppColors.onSurfaceVariant, fontSize: 17)),
              Text('289/6 (50.0 ov)', style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),

          // SA
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('SA', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 18)),
                  const SizedBox(width: 6),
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
              Text('142/3 (24.1 ov)', style: AppTypography.scoreDisplay(color: AppColors.primary, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 10),

          // Target strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'South Africa need 148 runs in 25.5 ov',
                    style: AppTypography.bodySm(color: AppColors.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'CRR 5.88 • RRR 4.57',
                  style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(MatchModel match) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                  'RESULT • 3rd Test • Headingley',
                  style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text('ENG won by 5 wkts', style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 40, child: Text('ENG', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 15))),
                      Text('325 & 296/5', style: AppTypography.scoreDisplay(color: AppColors.primary, fontSize: 17)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      SizedBox(width: 40, child: Text('NZ', style: AppTypography.headlineMd(color: AppColors.onSurfaceVariant, fontSize: 15))),
                      Text('280 & 340', style: AppTypography.scoreDisplay(color: AppColors.onSurfaceVariant, fontSize: 17)),
                    ],
                  ),
                ],
              ),
              Text('POTM: Joe Root', style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    size: 20,
                    color: AppColors.primaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('CSK vs MI', style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'El Clásico',
                              style: AppTypography.labelSm(color: AppColors.primaryContainer),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('Starts in 3h 15m • Wankhede',
                          style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() => _cskReminder = !_cskReminder);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.surfaceContainerHigh,
                  content: Text(
                    _cskReminder ? 'Reminder set for CSK vs MI!' : 'Reminder cancelled',
                    style: AppTypography.bodySm(color: AppColors.primary),
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            icon: Icon(
              _cskReminder ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
              color: _cskReminder ? AppColors.primaryContainer : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, size: 20, color: AppColors.primaryContainer),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Trending Pulse & Highlights',
                      style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('Updated 1m ago', style: AppTypography.labelSm(color: AppColors.secondary)),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildPulseCard(
                tag: '142 km/h',
                tagColor: AppColors.secondary,
                views: '98.4k',
                title: "Virat's 88m Flick Six",
                subtitle: 'Turned the chase on its head in 17th ov',
                buttonText: 'Watch Clip',
                icon: Icons.play_circle_outline_rounded,
              ),
              const SizedBox(width: 12),
              _buildPulseCard(
                tag: 'Clutch Wicket',
                tagColor: AppColors.errorContainer,
                views: '74.2k',
                title: "Starc's Toe-Crushing Yorker",
                subtitle: 'Uprooted off-stump at 149.8 km/h',
                buttonText: 'Video Replay',
                icon: Icons.slow_motion_video_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPulseCard({
    required String tag,
    required Color tagColor,
    required String views,
    required String title,
    required String subtitle,
    required String buttonText,
    required IconData icon,
  }) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tagColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tag,
                    style: AppTypography.labelSm(color: tagColor, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.visibility_outlined, size: 14, color: AppColors.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(views, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 15)),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.surfaceContainerHigh,
                    content: Text('Playing highlight clip: $title', style: AppTypography.bodySm(color: AppColors.primary)),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceContainerHigh,
                foregroundColor: AppColors.primaryContainer,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              icon: Icon(icon, size: 16),
              label: Text(buttonText, style: AppTypography.labelSm(color: AppColors.primaryContainer)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneCard() {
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
              Row(
                children: [
                  const Icon(Icons.military_tech_rounded, size: 18, color: AppColors.primaryContainer),
                  const SizedBox(width: 6),
                  Text('Milestone Watch', style: AppTypography.labelSm(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('22 runs to 3k', style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kohli: T20 World Cup All-Time Runs', style: AppTypography.bodySm(color: AppColors.onSurface)),
              Text('2,978 / 3,000', style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 6,
              color: AppColors.surfaceContainerLowest,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.992,
                child: Container(color: AppColors.primaryContainer),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVotingCard() {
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
              Row(
                children: [
                  const Icon(Icons.how_to_vote_rounded, size: 18, color: AppColors.secondary),
                  const SizedBox(width: 6),
                  Text('Match Impact Vote', style: AppTypography.labelSm(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('41.8k votes', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Who seals victory in the final overs?',
            style: AppTypography.bodyMd(color: AppColors.onSurface, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _votedCandidate = 'Kohli';
                      _kohliPct = 73;
                      _cumminsPct = 27;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _votedCandidate == 'Kohli' ? AppColors.primaryContainer : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kohli', style: AppTypography.labelMd(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            Text('Batsman', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                          ],
                        ),
                        Text('${_kohliPct.toInt()}%', style: AppTypography.headlineMd(color: AppColors.primaryContainer, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _votedCandidate = 'Cummins';
                      _cumminsPct = 29;
                      _kohliPct = 71;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _votedCandidate == 'Cummins' ? AppColors.secondary : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cummins', style: AppTypography.labelMd(color: AppColors.onSurface, fontWeight: FontWeight.bold)),
                            Text('Bowler', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                          ],
                        ),
                        Text('${_cumminsPct.toInt()}%', style: AppTypography.headlineMd(color: AppColors.secondary, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
