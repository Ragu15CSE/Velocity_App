import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/match_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'animated_odometer_text.dart';
import 'live_pulse_dot.dart';

/// Floating 64px Mini-Scorecard pill that persists across tabs when Match Centre is docked.
/// Supports tapping to re-expand and horizontal swiping to dismiss.
class MiniScorecard extends StatelessWidget {
  final MatchModel match;
  final VoidCallback onExpand;
  final VoidCallback onDismiss;

  const MiniScorecard({
    super.key,
    required this.match,
    required this.onExpand,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: const ValueKey('mini_scorecard_dismissible'),
      direction: DismissDirection.horizontal,
      onDismissed: (_) {
        HapticFeedback.lightImpact();
        onDismiss();
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.errorContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(32),
        ),
        child: const Icon(Icons.close_rounded, color: AppColors.error, size: 22),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.errorContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(32),
        ),
        child: const Icon(Icons.close_rounded, color: AppColors.error, size: 22),
      ),
      child: GestureDetector(
        onTap: onExpand,
        behavior: HitTestBehavior.opaque,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xF0131C24),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: AppColors.primaryContainer.withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: AppColors.primaryContainer.withValues(alpha: 0.12),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Live Pulse Dot (animated)
                  const LivePulseDot(
                    color: AppColors.secondary,
                    dotSize: 8,
                    margin: EdgeInsets.only(right: 10),
                  ),

                  // Match Info: Teams, Scores & Equation
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              // Team 1 Code
                              Text(
                                match.team1Code,
                                style: AppTypography.headlineMd(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),

                              // Team 1 Animated Score Odometer
                              AnimatedOdometerText(
                                text: match.team1Score,
                                style: AppTypography.scoreDisplay(
                                  color: AppColors.primaryContainer,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(width: 4),

                              // Team 1 Overs
                              Text(
                                '(${match.team1Overs})',
                                style: AppTypography.labelSm(
                                  color: AppColors.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(width: 8),

                              Text(
                                'v',
                                style: AppTypography.labelSm(
                                  color: AppColors.outline,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Team 2
                              Text(
                                '${match.team2Code} ${match.team2Score}',
                                style: AppTypography.labelSm(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),

                        // Match Equation / Target Subtitle
                        Text(
                          match.equation,
                          style: AppTypography.labelSm(
                            color: AppColors.secondary,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Action Button: Expand
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      size: 16,
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Dismiss Button
                  GestureDetector(
                    onTap: onDismiss,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
