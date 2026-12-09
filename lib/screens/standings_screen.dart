import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_motion.dart';
import '../models/standing_model.dart';
import '../data/mock_cricket_data.dart';
import '../widgets/live_pulse_dot.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen>
    with SingleTickerProviderStateMixin {
  int _selectedStageIndex = 0;
  final List<String> _stages = [
    'Super 8 • Grp 1',
    'Super 8 • Grp 2',
    'Group Stage',
  ];

  int? _expandedTeamIndex;
  late final AnimationController _cascadeController;

  @override
  void initState() {
    super.initState();
    _cascadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _cascadeController.dispose();
    super.dispose();
  }

  void _onStageSelected(int index) {
    if (_selectedStageIndex == index) return;
    setState(() {
      _selectedStageIndex = index;
      _expandedTeamIndex = null;
    });
    _cascadeController.reset();
    _cascadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final standings = _selectedStageIndex == 0
        ? MockCricketData.super8Group1
        : MockCricketData.super8Group2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 90, 16, 110),
      children: [
        // Tournament Selector & Live Table Pill
        _buildTournamentHeader(),
        const SizedBox(height: 12),

        // Stage Switcher Tabs
        _buildStageTabs(),
        const SizedBox(height: 14),

        // Qualification Legend Ribbon
        _buildLegendRibbon(),
        const SizedBox(height: 14),

        // Standings Table Header
        _buildTableHeader(),
        const SizedBox(height: 6),

        // Team Standings Rows with Staggered Entrance
        ...List.generate(standings.length, (index) {
          final item = standings[index];
          final isExpanded = _expandedTeamIndex == index;
          return _StaggeredTableRow(
            animation: _cascadeController,
            index: index,
            child: _buildTeamCard(item, index, isExpanded),
          );
        }),

        const SizedBox(height: 20),
        // Tournament Semi-Finals & Final Projection Card
        _buildKnockoutProjectionCard(),
      ],
    );
  }

  Widget _buildTournamentHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_rounded, size: 18, color: AppColors.primaryContainer),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'T20 World Cup 2026',
                    style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.outline),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LivePulseDot(
                color: AppColors.secondary,
                dotSize: 6,
                margin: EdgeInsets.only(right: 6),
              ),
              Text(
                'LIVE TABLE',
                style: AppTypography.labelSm(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStageTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: List.generate(_stages.length, (index) {
          final isSelected = _selectedStageIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => _onStageSelected(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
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
                  _stages[index],
                  style: AppTypography.labelSm(
                    color: isSelected ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLegendRibbon() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLegendDot(AppColors.primaryContainer, 'Semis (Top 2)', textColor: AppColors.primary),
          _buildLegendDot(AppColors.secondary, 'Contention'),
          _buildLegendDot(AppColors.errorContainer, 'Eliminated'),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label, {Color? textColor}) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.6),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.labelSm(
            color: textColor ?? AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text('# TEAM', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text('P', textAlign: TextAlign.center, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text('W', textAlign: TextAlign.center, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 1, child: Text('L', textAlign: TextAlign.center, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 2, child: Text('NRR', textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant))),
          Expanded(flex: 2, child: Text('PTS', textAlign: TextAlign.right, style: AppTypography.labelSm(color: AppColors.primaryContainer, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildTeamCard(StandingModel item, int index, bool isExpanded) {
    Color rankBg = index == 0 ? AppColors.primaryContainer : AppColors.surfaceContainerHigh;
    Color rankFg = index == 0 ? AppColors.onPrimaryContainer : AppColors.primary;
    Color statusDotColor = item.status == QualificationStatus.qualified
        ? AppColors.primaryContainer
        : item.status == QualificationStatus.contention
            ? AppColors.secondary
            : AppColors.errorContainer;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: index == 0
              ? AppColors.primaryContainer.withValues(alpha: 0.3)
              : AppColors.outlineVariant.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _expandedTeamIndex = isExpanded ? null : index;
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  // Rank & Team Name
                  Expanded(
                    flex: 5,
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: rankBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${item.rank}',
                            style: AppTypography.labelSm(color: rankFg, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusDotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.teamCode,
                          style: AppTypography.headlineMd(color: AppColors.primary, fontSize: 15),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            item.teamName,
                            style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Numbers
                  Expanded(flex: 1, child: Text('${item.played}', textAlign: TextAlign.center, style: AppTypography.bodySm(color: AppColors.onSurface))),
                  Expanded(flex: 1, child: Text('${item.won}', textAlign: TextAlign.center, style: AppTypography.bodySm(color: AppColors.onSurface))),
                  Expanded(flex: 1, child: Text('${item.lost}', textAlign: TextAlign.center, style: AppTypography.bodySm(color: AppColors.onSurfaceVariant))),
                  Expanded(flex: 2, child: Text(item.netRunRate, textAlign: TextAlign.right, style: AppTypography.bodySm(color: AppColors.onSurface))),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${item.points}',
                      textAlign: TextAlign.right,
                      style: AppTypography.headlineMd(
                        color: index == 0 ? AppColors.primaryContainer : AppColors.primary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expanded Details: Form & Next Match with AnimatedSize (200ms, curveStandard)
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: AppMotion.curveStandard,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? Container(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Divider(color: AppColors.surfaceContainerHigh, height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Recent Form: ', style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                                  ...item.form.map((f) {
                                    final isWin = f == 'W';
                                    return Container(
                                      margin: const EdgeInsets.only(left: 5),
                                      width: 22,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: isWin
                                            ? AppColors.primaryContainer
                                            : AppColors.errorContainer.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(999),
                                        border: isWin
                                            ? null
                                            : Border.all(
                                                color: AppColors.errorContainer.withValues(alpha: 0.85),
                                                width: 1,
                                              ),
                                        boxShadow: isWin
                                            ? [
                                                BoxShadow(
                                                  color: AppColors.primaryContainer.withValues(alpha: 0.4),
                                                  blurRadius: 6,
                                                ),
                                              ]
                                            : null,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        f,
                                        style: AppTypography.labelSm(
                                          color: isWin
                                              ? AppColors.onPrimaryContainer
                                              : AppColors.error,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  item.nextMatch,
                                  style: AppTypography.labelSm(color: AppColors.secondary, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKnockoutProjectionCard() {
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
              Text(
                'KNOCKOUT STAGE BRACKET',
                style: AppTypography.labelSm(
                  color: AppColors.primaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.account_tree_rounded, size: 18, color: AppColors.secondary),
            ],
          ),
          const SizedBox(height: 14),
          // Bracket layout: 2 Semi-Finals on left, CustomPainter connectors, Grand Final on right
          IntrinsicHeight(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _BracketConnectorPainter(
                      completedColor: AppColors.primaryContainer.withValues(alpha: 0.65),
                      liveColor: AppColors.secondary,
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left column: Semi-Finals 1 & 2
                    Expanded(
                      flex: 5,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildBracketBox(
                            stage: 'SEMI-FINAL 1',
                            teams: 'IND vs WI',
                            status: 'IND +34 runs',
                            isCompleted: true,
                          ),
                          const SizedBox(height: 12),
                          _buildBracketBox(
                            stage: 'SEMI-FINAL 2',
                            teams: 'ENG vs AUS',
                            status: 'AUS +4 wkts',
                            isCompleted: true,
                          ),
                        ],
                      ),
                    ),
                    // Gap for bracket connector lines
                    const SizedBox(width: 28),
                    // Right column: Grand Final (vertically centered)
                    Expanded(
                      flex: 5,
                      child: _buildBracketBox(
                        stage: 'GRAND FINAL',
                        teams: 'IND vs AUS',
                        status: 'LIVE • MCG',
                        isLive: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBracketBox({
    required String stage,
    required String teams,
    required String status,
    bool isCompleted = false,
    bool isLive = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isLive
            ? const Color(0xFF0E2126)
            : AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isLive
              ? AppColors.secondary.withValues(alpha: 0.55)
              : isCompleted
                  ? AppColors.primaryContainer.withValues(alpha: 0.28)
                  : AppColors.outlineVariant.withValues(alpha: 0.2),
          width: isLive ? 1.2 : 1.0,
        ),
        boxShadow: isLive
            ? [
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.14),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (isLive) ...[
                const LivePulseDot(
                  color: AppColors.secondary,
                  dotSize: 5,
                  margin: EdgeInsets.only(right: 5),
                ),
              ],
              Flexible(
                child: Text(
                  stage,
                  style: AppTypography.labelSm(
                    color: isLive ? AppColors.secondary : AppColors.onSurfaceVariant,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            teams,
            style: AppTypography.labelMd(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isLive
                  ? AppColors.secondary.withValues(alpha: 0.18)
                  : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              status,
              style: AppTypography.labelSm(
                color: isLive
                    ? AppColors.secondary
                    : isCompleted
                        ? AppColors.primaryContainer
                        : AppColors.onSurface,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws tournament bracket connector lines from the two Semi-Final boxes (left)
/// into the Grand Final box (right).
class _BracketConnectorPainter extends CustomPainter {
  final Color completedColor;
  final Color liveColor;

  _BracketConnectorPainter({
    required this.completedColor,
    required this.liveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Left column occupies flex 5, gap is 28px, right column occupies flex 5.
    final double colWidth = (size.width - 28.0) / 2.0;
    final double leftX = colWidth;
    final double midX = colWidth + 14.0;
    final double rightX = colWidth + 28.0;

    // Approximate vertical centers of SF1 (top quarter) and SF2 (bottom quarter)
    final double topY = size.height * 0.23;
    final double bottomY = size.height * 0.77;
    final double centerY = size.height * 0.50;

    final completedPaint = Paint()
      ..color = completedColor
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Top semi-final branch -> center
    final topPath = Path()
      ..moveTo(leftX, topY)
      ..lineTo(midX, topY)
      ..lineTo(midX, centerY);
    canvas.drawPath(topPath, completedPaint);

    // Bottom semi-final branch -> center
    final bottomPath = Path()
      ..moveTo(leftX, bottomY)
      ..lineTo(midX, bottomY)
      ..lineTo(midX, centerY);
    canvas.drawPath(bottomPath, completedPaint);

    // Final entry dashed/glowing emerald segment from midX to rightX
    final livePaint = Paint()
      ..color = liveColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(midX, centerY), Offset(rightX, centerY), livePaint);

    // Junction node dot
    canvas.drawCircle(
      Offset(midX, centerY),
      3.0,
      Paint()..color = liveColor,
    );
  }

  @override
  bool shouldRepaint(covariant _BracketConnectorPainter oldDelegate) =>
      completedColor != oldDelegate.completedColor ||
      liveColor != oldDelegate.liveColor;
}

/// Staggers the entrance of each table row by 25ms (capped at first 10 rows):
/// fades opacity 0 -> 1 and translates Y: +12px -> 0px using curveStandard.
class _StaggeredTableRow extends StatelessWidget {
  final Animation<double> animation;
  final int index;
  final Widget child;

  const _StaggeredTableRow({
    required this.animation,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Stagger capped at first 10 rows
    final clampedIndex = index.clamp(0, 9);
    const totalDurationMs = 500.0;
    final startMs = clampedIndex * 25.0;
    const itemDurationMs = 240.0;

    final startInterval = (startMs / totalDurationMs).clamp(0.0, 0.7);
    final endInterval = ((startMs + itemDurationMs) / totalDurationMs).clamp(0.1, 1.0);

    final subAnimation = CurvedAnimation(
      parent: animation,
      curve: Interval(
        startInterval,
        endInterval,
        curve: AppMotion.curveStandard,
      ),
    );

    return AnimatedBuilder(
      animation: subAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: subAnimation.value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1.0 - subAnimation.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
