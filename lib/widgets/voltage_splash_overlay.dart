import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

/// App opening & loading overlay ("Voltage Surge & Floodlight Ignition").
///
/// Timeline (~1.85s):
/// - 0.00–0.35: Stadium floodlight beams sweep in; Electric Lime bolt crest pops
///              with a radial shockwave ring.
/// - 0.22–0.72: "VOLTAGE / CRICKET ANALYTICS" wordmark reveals and the
///              telemetry progress bar charges 0% -> 100%.
/// - 0.78–1.00: Splash zooms out (scale 1.0 -> 1.12, opacity 1.0 -> 0.0) and
///              invokes [onCompleted].
class VoltageSplashOverlay extends StatefulWidget {
  final VoidCallback onCompleted;

  const VoltageSplashOverlay({
    super.key,
    required this.onCompleted,
  });

  @override
  State<VoltageSplashOverlay> createState() => _VoltageSplashOverlayState();
}

class _VoltageSplashOverlayState extends State<VoltageSplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1850),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onCompleted();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _interval(double t, double start, double end,
      [Curve curve = Curves.linear]) {
    if (t <= start) return 0.0;
    if (t >= end) return 1.0;
    return curve.transform((t - start) / (end - start));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;

        final beamT = _interval(t, 0.02, 0.35, Curves.easeOut);
        final crestT = _interval(t, 0.05, 0.35, AppMotion.curveSpring);
        final shockT = _interval(t, 0.08, 0.54, AppMotion.curveStandard);
        final textT = _interval(t, 0.22, 0.44, AppMotion.curveStandard);
        final barT = _interval(t, 0.25, 0.72, Curves.easeInOutCubic);
        final exitT = _interval(t, 0.78, 1.0, AppMotion.curveStandard);

        final String statusLabel;
        final Color statusColor;
        if (t < 0.38) {
          statusLabel = 'IGNITING FLOODLIGHTS...';
          statusColor = AppColors.onSurfaceVariant;
        } else if (t < 0.68) {
          statusLabel = 'SYNCING LIVE TELEMETRY...';
          statusColor = AppColors.onSurfaceVariant;
        } else {
          statusLabel = 'MCG FEED READY';
          statusColor = AppColors.primaryContainer;
        }

        return IgnorePointer(
          ignoring: exitT > 0.2,
          child: Opacity(
            opacity: (1.0 - exitT).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 1.0 + (0.12 * exitT),
              child: Container(
                color: AppColors.surfaceContainerLowest,
                child: Stack(
                  children: [
                    // Left stadium floodlight beam
                    Positioned(
                      top: -60,
                      left: -50,
                      child: Opacity(
                        opacity: beamT,
                        child: Transform.rotate(
                          angle: 0.28,
                          child: Container(
                            width: 220,
                            height: 360,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.primaryContainer
                                      .withValues(alpha: 0.18),
                                  AppColors.primaryContainer
                                      .withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Right stadium floodlight beam
                    Positioned(
                      top: -60,
                      right: -50,
                      child: Opacity(
                        opacity: beamT,
                        child: Transform.rotate(
                          angle: -0.28,
                          child: Container(
                            width: 220,
                            height: 360,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.secondary.withValues(alpha: 0.18),
                                  AppColors.secondary.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Center crest, wordmark & telemetry loader
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 110,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Radial shockwave ring
                                if (shockT > 0.0 && shockT < 1.0)
                                  Opacity(
                                    opacity: (1.0 - shockT).clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale: 0.65 + (2.0 * shockT),
                                      child: Container(
                                        width: 68,
                                        height: 68,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: AppColors.primaryContainer,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                // Electric Lime Bolt Crest
                                Opacity(
                                  opacity: crestT.clamp(0.0, 1.0),
                                  child: Transform.scale(
                                    scale: 0.45 + (0.55 * crestT),
                                    child: Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primaryContainer
                                                .withValues(alpha: 0.45),
                                            blurRadius: 28,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.bolt_rounded,
                                        size: 40,
                                        color: AppColors.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Wordmark reveal
                          Opacity(
                            opacity: textT.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 10 * (1.0 - textT)),
                              child: Column(
                                children: [
                                  Text(
                                    'VOLTAGE',
                                    style: AppTypography.headlineLg(
                                      color: AppColors.primary,
                                      fontSize: 22,
                                    ).copyWith(letterSpacing: 5.0),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'CRICKET ANALYTICS',
                                    style: AppTypography.labelSm(
                                      color: AppColors.secondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ).copyWith(letterSpacing: 3.2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Telemetry Progress Bar + Status Ticker
                          SizedBox(
                            width: 190,
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 5,
                                    color: AppColors.surfaceContainer,
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: barT.clamp(0.0, 1.0),
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.secondary,
                                              AppColors.primaryContainer,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  statusLabel,
                                  style: AppTypography.labelSm(
                                    color: statusColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ).copyWith(letterSpacing: 1.6),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
