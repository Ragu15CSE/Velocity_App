import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

/// Animated win probability bar.
///
/// On first render, the lime fill animates from 0 → [team1Pct] over
/// [AppMotion.durationHero] (320 ms). On subsequent data changes the
/// bar interpolates smoothly using [TweenAnimationBuilder].
///
/// A sweeping shimmer overlay passes over the lime segment using a
/// repeating [AnimationController], giving the bar a live "breathing" feel.
class WinProbBar extends StatefulWidget {
  final String team1Code;
  final double team1Pct;
  final String team2Code;
  final double team2Pct;

  const WinProbBar({
    super.key,
    required this.team1Code,
    required this.team1Pct,
    required this.team2Code,
    required this.team2Pct,
  });

  @override
  State<WinProbBar> createState() => _WinProbBarState();
}

class _WinProbBarState extends State<WinProbBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${widget.team1Code} ${widget.team1Pct.toStringAsFixed(0)}%',
              style: AppTypography.labelSm(
                color: AppColors.primaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'WIN PROBABILITY',
              style: AppTypography.labelSm(
                color: AppColors.onSurfaceVariant,
                fontSize: 9,
              ),
            ),
            Text(
              '${widget.team2Code} ${widget.team2Pct.toStringAsFixed(0)}%',
              style: AppTypography.labelSm(
                color: AppColors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Animated fill via TweenAnimationBuilder — reacts to pct changes
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: widget.team1Pct),
          duration: AppMotion.durationHero,
          curve: AppMotion.curveStandard,
          builder: (context, animatedPct, _) {
            final team2Pct = (100.0 - animatedPct).clamp(0.0, 100.0);
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: Stack(
                  children: [
                    // Base track
                    Container(color: AppColors.surfaceContainerHighest),

                    // Lime fill with shimmer overlay
                    FractionallySizedBox(
                      widthFactor: animatedPct / 100.0,
                      child: Stack(
                        children: [
                          // Lime fill with right-side glow edge
                          Container(
                            decoration: const BoxDecoration(
                              color: AppColors.primaryContainer,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.glowLime,
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                          // Sweeping shimmer
                          AnimatedBuilder(
                            animation: _shimmerController,
                            builder: (_, __) {
                              return ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback: (bounds) {
                                  final double pos = _shimmerController.value;
                                  return LinearGradient(
                                    begin: Alignment(-1.5 + pos * 3.5, 0),
                                    end: Alignment(-0.5 + pos * 3.5, 0),
                                    colors: const [
                                      Colors.transparent,
                                      Colors.white,
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  ).createShader(bounds);
                                },
                                child: Container(
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Coral fill (team 2) aligned to the right
                    Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: team2Pct / 100.0,
                        child: Container(
                          margin: const EdgeInsets.only(left: 2),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(999),
                              bottomRight: Radius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
