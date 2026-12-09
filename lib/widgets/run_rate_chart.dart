import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

enum RunRateChartMode { worm, manhattan }

/// CustomPainter Run-Rate & Chase Momentum Chart supporting two modes:
/// - [RunRateChartMode.worm]: Cumulative runs worm comparing Team 1 vs Team 2
///   with wicket markers (`W` coral dots) and death-over zone highlight (16-20).
/// - [RunRateChartMode.manhattan]: Over-by-over runs bar chart with wicket badges.
class RunRateChart extends StatefulWidget {
  final String team1Code;
  final String team2Code;

  const RunRateChart({
    super.key,
    required this.team1Code,
    required this.team2Code,
  });

  @override
  State<RunRateChart> createState() => _RunRateChartState();
}

class _RunRateChartState extends State<RunRateChart>
    with SingleTickerProviderStateMixin {
  RunRateChartMode _mode = RunRateChartMode.worm;
  late final AnimationController _controller;

  // Per-over runs for Team 1 (chase up to 19 overs: 178) & Team 2 (20 overs: 174)
  static const List<int> _team1OverRuns = [
    8, 10, 6, 12, 9, 11, 7, 6, 8, 10, 9, 11, 8, 7, 10, 14, 11, 11, 10,
  ];
  static const List<int> _team2OverRuns = [
    6, 9, 8, 11, 7, 8, 9, 5, 7, 8, 10, 9, 8, 6, 9, 12, 11, 13, 10, 14,
  ];

  // 1-based over indices where wickets fell
  static const Set<int> _team1WicketOvers = {3, 8, 14, 18};
  static const Set<int> _team2WicketOvers = {2, 6, 10, 13, 16, 18, 19, 20};

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setMode(RunRateChartMode mode) {
    if (_mode == mode) return;
    HapticFeedback.selectionClick();
    setState(() => _mode = mode);
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header + Mode Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CHASE MOMENTUM',
                      style: AppTypography.labelSm(
                        color: AppColors.primaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _mode == RunRateChartMode.worm
                          ? 'Cumulative Runs • Death Overs Shaded'
                          : 'Runs Per Over • Wicket Markers',
                      style: AppTypography.bodySm(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 10,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeChip('Worm', RunRateChartMode.worm),
                    _buildModeChip('Overs', RunRateChartMode.manhattan),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Legend Row
          Row(
            children: [
              _buildLegendItem(AppColors.primaryContainer, widget.team1Code),
              const SizedBox(width: 12),
              _buildLegendItem(AppColors.onSurfaceVariant, widget.team2Code),
              const SizedBox(width: 12),
              _buildLegendItem(AppColors.errorContainer, 'Wicket'),
            ],
          ),
          const SizedBox(height: 10),

          // Chart Canvas
          SizedBox(
            height: 150,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t =
                    AppMotion.curveStandard.transform(_controller.value);
                return CustomPaint(
                  painter: _mode == RunRateChartMode.worm
                      ? _WormChartPainter(
                          team1OverRuns: _team1OverRuns,
                          team2OverRuns: _team2OverRuns,
                          team1Wickets: _team1WicketOvers,
                          team2Wickets: _team2WicketOvers,
                          progress: t,
                        )
                      : _ManhattanChartPainter(
                          team1OverRuns: _team1OverRuns,
                          team2OverRuns: _team2OverRuns,
                          team1Wickets: _team1WicketOvers,
                          progress: t,
                        ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // X-axis labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Ov 1', style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9)),
              Text('Ov 6 (PP)', style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9)),
              Text('Ov 12', style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9)),
              Text('Ov 16 (Death)', style: AppTypography.labelSm(color: AppColors.secondary, fontSize: 9)),
              Text('Ov 20', style: AppTypography.labelSm(color: AppColors.outline, fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip(String label, RunRateChartMode mode) {
    final isSelected = _mode == mode;
    return GestureDetector(
      onTap: () => _setMode(mode),
      child: AnimatedContainer(
        duration: AppMotion.durationFast,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm(
            color: isSelected
                ? AppColors.onPrimaryContainer
                : AppColors.onSurfaceVariant,
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.labelSm(
            color: AppColors.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _WormChartPainter extends CustomPainter {
  final List<int> team1OverRuns;
  final List<int> team2OverRuns;
  final Set<int> team1Wickets;
  final Set<int> team2Wickets;
  final double progress;

  _WormChartPainter({
    required this.team1OverRuns,
    required this.team2OverRuns,
    required this.team1Wickets,
    required this.team2Wickets,
    required this.progress,
  });

  List<double> _cumulative(List<int> overs) {
    final res = <double>[0];
    double sum = 0;
    for (final r in overs) {
      sum += r;
      res.add(sum);
    }
    return res;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cum1 = _cumulative(team1OverRuns);
    final cum2 = _cumulative(team2OverRuns);
    final double maxRuns = math.max(cum1.last, cum2.last) + 12.0;

    // 1. Death-over acceleration zone highlight (overs 16-20)
    final double deathLeft = (15 / 20.0) * size.width;
    canvas.drawRect(
      Rect.fromLTRB(deathLeft, 0, size.width, size.height),
      Paint()..color = AppColors.secondary.withValues(alpha: 0.06),
    );

    // 2. Horizontal grid lines (4 steps)
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 3; i++) {
      final y = size.height * (i / 4.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    Offset pointFor(int overIdx, double runs) {
      final x = (overIdx / 20.0) * size.width;
      final y = size.height - (runs / maxRuns) * (size.height - 10) - 4;
      return Offset(x, y);
    }

    // 3. Team 2 Worm (subtle slate)
    final path2 = Path();
    for (int i = 0; i < cum2.length; i++) {
      final p = pointFor(i, cum2[i]);
      if (i == 0) {
        path2.moveTo(p.dx, p.dy);
      } else {
        path2.lineTo(p.dx, p.dy);
      }
    }
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    canvas.drawPath(
      path2,
      Paint()
        ..color = AppColors.onSurfaceVariant.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 4. Team 1 Worm (Electric Lime + gradient fill)
    final path1 = Path();
    final fill1 = Path();
    for (int i = 0; i < cum1.length; i++) {
      final p = pointFor(i, cum1[i]);
      if (i == 0) {
        path1.moveTo(p.dx, p.dy);
        fill1.moveTo(p.dx, size.height);
        fill1.lineTo(p.dx, p.dy);
      } else {
        path1.lineTo(p.dx, p.dy);
        fill1.lineTo(p.dx, p.dy);
      }
    }
    final lastP1 = pointFor(cum1.length - 1, cum1.last);
    fill1.lineTo(lastP1.dx, size.height);
    fill1.close();

    canvas.drawPath(
      fill1,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryContainer.withValues(alpha: 0.24),
            AppColors.primaryContainer.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      path1,
      Paint()
        ..color = AppColors.primaryContainer
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 5. Wicket dots on Team 1 curve
    for (final wOver in team1Wickets) {
      if (wOver < cum1.length) {
        final wp = pointFor(wOver, cum1[wOver]);
        canvas.drawCircle(wp, 4.0, Paint()..color = AppColors.errorContainer);
        canvas.drawCircle(
          wp,
          4.0,
          Paint()
            ..color = AppColors.surface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WormChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ManhattanChartPainter extends CustomPainter {
  final List<int> team1OverRuns;
  final List<int> team2OverRuns;
  final Set<int> team1Wickets;
  final double progress;

  _ManhattanChartPainter({
    required this.team1OverRuns,
    required this.team2OverRuns,
    required this.team1Wickets,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double maxOverRuns = 16.0;
    final double slotWidth = size.width / 20.0;
    final double barWidth = (slotWidth - 4.0) / 2.0;

    // Horizontal grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 3; i++) {
      final y = size.height * (i / 4.0);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (int i = 0; i < 20; i++) {
      final double xBase = i * slotWidth + 2.0;

      // Team 2 bar
      if (i < team2OverRuns.length) {
        final h2 = (team2OverRuns[i] / maxOverRuns) * (size.height - 14) * progress;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(xBase, size.height - h2, barWidth, h2),
            const Radius.circular(2),
          ),
          Paint()..color = AppColors.onSurfaceVariant.withValues(alpha: 0.45),
        );
      }

      // Team 1 bar
      if (i < team1OverRuns.length) {
        final h1 = (team1OverRuns[i] / maxOverRuns) * (size.height - 14) * progress;
        final double x1 = xBase + barWidth + 1.0;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x1, size.height - h1, barWidth, h1),
            const Radius.circular(2),
          ),
          Paint()..color = AppColors.primaryContainer,
        );

        // Wicket dot above Team 1 bar
        if (team1Wickets.contains(i + 1) && progress > 0.7) {
          canvas.drawCircle(
            Offset(x1 + barWidth / 2, size.height - h1 - 5),
            2.6,
            Paint()..color = AppColors.errorContainer,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ManhattanChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
