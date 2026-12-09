import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

/// Filter options for the interactive Wagon Wheel shot map.
enum WagonShotFilter { all, sixes, fours, singles }

/// Represents a single scoring shot radiating from the batter's crease.
class WagonShot {
  /// Angle in degrees where 0° = Straight / Bowler's end (down),
  /// 90° = Leg side (right for RHB), -90° = Off side (left for RHB),
  /// 180° = Behind wicket (top).
  final double angleDeg;

  /// Normalized radial reach from crease (0.0 to 1.0 of boundary radius).
  final double distance;

  /// Runs scored on this shot (1, 2, 3, 4, or 6).
  final int runs;

  const WagonShot({
    required this.angleDeg,
    required this.distance,
    required this.runs,
  });
}

/// Interactive CustomPainter Wagon Wheel with animated radial shot vectors,
/// stadium turf markings, and tappable shot-type filters.
class WagonWheel extends StatefulWidget {
  final String batterName;
  final String scoreLabel;

  const WagonWheel({
    super.key,
    this.batterName = 'VIRAT KOHLI',
    this.scoreLabel = '78* (49)',
  });

  @override
  State<WagonWheel> createState() => _WagonWheelState();
}

class _WagonWheelState extends State<WagonWheel>
    with SingleTickerProviderStateMixin {
  WagonShotFilter _filter = WagonShotFilter.all;
  late final AnimationController _controller;

  // Realistic shot map for a 78* (49) knock: 3x6, 7x4, 18 singles/2s
  static const List<WagonShot> _shots = [
    // Sixes (3)
    WagonShot(angleDeg: 34, distance: 1.0, runs: 6), // Long-on / Cow corner
    WagonShot(angleDeg: 62, distance: 1.0, runs: 6), // Deep mid-wicket
    WagonShot(angleDeg: -14, distance: 1.0, runs: 6), // Straight down the ground

    // Fours (7)
    WagonShot(angleDeg: -58, distance: 0.96, runs: 4), // Extra cover
    WagonShot(angleDeg: -76, distance: 0.96, runs: 4), // Cover point
    WagonShot(angleDeg: -125, distance: 0.95, runs: 4), // Third man steer
    WagonShot(angleDeg: 78, distance: 0.96, runs: 4), // Mid-wicket whip
    WagonShot(angleDeg: 112, distance: 0.96, runs: 4), // Square leg pull
    WagonShot(angleDeg: 142, distance: 0.95, runs: 4), // Fine leg glance
    WagonShot(angleDeg: 16, distance: 0.96, runs: 4), // Straight drive

    // Singles / 2s (18)
    WagonShot(angleDeg: -42, distance: 0.56, runs: 1),
    WagonShot(angleDeg: -65, distance: 0.62, runs: 2),
    WagonShot(angleDeg: -95, distance: 0.52, runs: 1),
    WagonShot(angleDeg: -112, distance: 0.68, runs: 2),
    WagonShot(angleDeg: -28, distance: 0.48, runs: 1),
    WagonShot(angleDeg: 24, distance: 0.54, runs: 1),
    WagonShot(angleDeg: 45, distance: 0.66, runs: 2),
    WagonShot(angleDeg: 54, distance: 0.45, runs: 1),
    WagonShot(angleDeg: 72, distance: 0.58, runs: 1),
    WagonShot(angleDeg: 88, distance: 0.64, runs: 2),
    WagonShot(angleDeg: 102, distance: 0.50, runs: 1),
    WagonShot(angleDeg: 126, distance: 0.60, runs: 1),
    WagonShot(angleDeg: 155, distance: 0.46, runs: 1),
    WagonShot(angleDeg: -148, distance: 0.44, runs: 1),
    WagonShot(angleDeg: 8, distance: 0.58, runs: 2),
    WagonShot(angleDeg: -82, distance: 0.42, runs: 1),
    WagonShot(angleDeg: 38, distance: 0.52, runs: 1),
    WagonShot(angleDeg: 118, distance: 0.70, runs: 2),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectFilter(WagonShotFilter next) {
    HapticFeedback.selectionClick();
    setState(() {
      _filter = _filter == next ? WagonShotFilter.all : next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'WAGON WHEEL • ${widget.batterName}',
                  style: AppTypography.labelSm(
                    color: AppColors.primaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.scoreLabel,
                  style: AppTypography.labelSm(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Ground Canvas
          Center(
            child: SizedBox(
              width: 236,
              height: 236,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _WagonWheelPainter(
                      shots: _shots,
                      filter: _filter,
                      progress: AppMotion.curveStandard
                          .transform(_controller.value),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Tappable Filter Pills
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildFilterPill(
                label: 'All (28)',
                color: AppColors.primary,
                filter: WagonShotFilter.all,
              ),
              _buildFilterPill(
                label: 'Sixes (3)',
                color: AppColors.primaryContainer,
                filter: WagonShotFilter.sixes,
              ),
              _buildFilterPill(
                label: 'Fours (7)',
                color: AppColors.secondary,
                filter: WagonShotFilter.fours,
              ),
              _buildFilterPill(
                label: '1s / 2s (18)',
                color: AppColors.onSurfaceVariant,
                filter: WagonShotFilter.singles,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Strongest Zone Summary Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'STRONGEST ZONE',
                  style: AppTypography.labelSm(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
                Flexible(
                  child: Text(
                    _zoneSummary(_filter),
                    style: AppTypography.labelSm(
                      color: AppColors.primaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _zoneSummary(WagonShotFilter filter) {
    switch (filter) {
      case WagonShotFilter.sixes:
        return 'Long-On & Mid-Wicket • 100% of 6s';
      case WagonShotFilter.fours:
        return 'Cover & Mid-Wicket • 5 of 7 fours';
      case WagonShotFilter.singles:
        return 'Leg-Side Rotation • 61% of 1s/2s';
      case WagonShotFilter.all:
        return 'Mid-Wicket / Long-On • 42% of runs';
    }
  }

  Widget _buildFilterPill({
    required String label,
    required Color color,
    required WagonShotFilter filter,
  }) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () => _selectFilter(filter),
      child: AnimatedContainer(
        duration: AppMotion.durationFast,
        curve: AppMotion.curveStandard,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.18)
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.75)
                : AppColors.outlineVariant.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTypography.labelSm(
                color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WagonWheelPainter extends CustomPainter {
  final List<WagonShot> shots;
  final WagonShotFilter filter;
  final double progress;

  _WagonWheelPainter({
    required this.shots,
    required this.filter,
    required this.progress,
  });

  bool _matchesFilter(WagonShot shot) {
    switch (filter) {
      case WagonShotFilter.all:
        return true;
      case WagonShotFilter.sixes:
        return shot.runs == 6;
      case WagonShotFilter.fours:
        return shot.runs == 4;
      case WagonShotFilter.singles:
        return shot.runs < 4;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // 1. Outfield turf radial gradient
    final turfPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF142A2E),
          const Color(0xFF0C171E),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, turfPaint);

    // 2. Boundary rope ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.secondary.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 3. 30-yard infield circle
    canvas.drawCircle(
      center,
      radius * 0.52,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 4. Faint 8-sector field lines
    final sectorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 8; i++) {
      final rad = (i * 45.0) * math.pi / 180.0;
      canvas.drawLine(
        center,
        Offset(
          center.dx + math.cos(rad) * radius,
          center.dy + math.sin(rad) * radius,
        ),
        sectorPaint,
      );
    }

    // 5. Pitch strip (centered vertically)
    final pitchRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 14, height: 48),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      pitchRect,
      Paint()..color = AppColors.surfaceBright.withValues(alpha: 0.85),
    );
    // Crease origin (batter stands near top end of pitch)
    final origin = Offset(center.dx, center.dy - 14);

    // 6. Draw shots (dimmed shots first, highlighted shots on top)
    final orderedShots = [...shots]..sort((a, b) {
        final aMatch = _matchesFilter(a) ? 1 : 0;
        final bMatch = _matchesFilter(b) ? 1 : 0;
        if (aMatch != bMatch) return aMatch.compareTo(bMatch);
        return a.runs.compareTo(b.runs);
      });

    for (int i = 0; i < orderedShots.length; i++) {
      final shot = orderedShots[i];
      final isHighlighted = _matchesFilter(shot);

      // Slight per-shot stagger
      final double staggerStart = (i / orderedShots.length) * 0.35;
      final double shotT =
          ((progress - staggerStart) / (1.0 - staggerStart)).clamp(0.0, 1.0);
      if (shotT <= 0.0) continue;

      // Convert angleDeg (0° = straight down toward bowler) to canvas radians
      final double rad = (90.0 - shot.angleDeg) * math.pi / 180.0;
      final double maxReach = radius * shot.distance;
      final Offset endPoint = Offset(
        origin.dx + math.cos(rad) * maxReach * shotT,
        origin.dy + math.sin(rad) * maxReach * shotT,
      );

      // Clamp endpoint inside the circular boundary
      final Offset delta = endPoint - center;
      final double distFromCenter = delta.distance;
      final Offset clampedEnd = distFromCenter > radius
          ? center + (delta / distFromCenter) * radius
          : endPoint;

      final Color baseColor = shot.runs == 6
          ? AppColors.primaryContainer
          : shot.runs == 4
              ? AppColors.secondary
              : AppColors.onSurfaceVariant;

      final double alpha = isHighlighted
          ? (shot.runs >= 4 ? 0.92 : 0.45)
          : 0.08;

      final double strokeWidth = shot.runs == 6
          ? 2.6
          : shot.runs == 4
              ? 2.0
              : 1.25;

      // Soft glow for highlighted boundaries
      if (isHighlighted && shot.runs >= 4) {
        canvas.drawLine(
          origin,
          clampedEnd,
          Paint()
            ..color = baseColor.withValues(alpha: 0.25)
            ..strokeWidth = strokeWidth + 3.0
            ..strokeCap = StrokeCap.round,
        );
      }

      canvas.drawLine(
        origin,
        clampedEnd,
        Paint()
          ..color = baseColor.withValues(alpha: alpha)
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );

      if (isHighlighted && shot.runs >= 4 && shotT > 0.75) {
        canvas.drawCircle(
          clampedEnd,
          shot.runs == 6 ? 3.5 : 2.8,
          Paint()..color = baseColor,
        );
      }
    }

    // Batter crease dot on top
    canvas.drawCircle(
      origin,
      3.5,
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant _WagonWheelPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.filter != filter ||
      oldDelegate.shots != shots;
}
