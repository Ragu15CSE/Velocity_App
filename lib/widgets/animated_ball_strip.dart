import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import 'ball_badge.dart';

/// Displays a horizontal sequence of [BallBadge]s with a staggered entrance
/// animation (scale + slide from right + fade in), driven by [AppMotion.curveSpring].
///
/// The last ball in the list is treated as the most recent and receives a
/// soft lime ring glow to draw the eye. Each badge staggers by [staggerMs]
/// milliseconds from the previous one.
///
/// Re-trigger the entrance by changing [animationKey] (e.g., wrap in
/// a [ValueKey] tied to the current over number).
class AnimatedBallStrip extends StatefulWidget {
  final List<String> outcomes;
  final double badgeSize;
  final double spacing;
  final int staggerMs;
  final bool highlightLast;
  /// Pass a new key whenever the over changes to replay the entrance.
  final Key? animationKey;

  const AnimatedBallStrip({
    super.key,
    required this.outcomes,
    this.badgeSize = 26,
    this.spacing = 6,
    this.staggerMs = 60,
    this.highlightLast = true,
    this.animationKey,
  });

  @override
  State<AnimatedBallStrip> createState() => _AnimatedBallStripState();
}

class _AnimatedBallStripState extends State<AnimatedBallStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final totalMs =
        (widget.outcomes.length - 1) * widget.staggerMs + 320;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    )..forward();
  }

  @override
  void didUpdateWidget(AnimatedBallStrip old) {
    super.didUpdateWidget(old);
    if (widget.animationKey != old.animationKey) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.outcomes.length, (index) {
            final isLast =
                widget.highlightLast && index == widget.outcomes.length - 1;

            // Per-badge interval: each badge starts staggerMs after the previous
            final double startMs = index * widget.staggerMs.toDouble();
            const double itemDurationMs = 320.0;
            final double totalMs =
                ((widget.outcomes.length - 1) * widget.staggerMs + itemDurationMs);
            final double start = (startMs / totalMs).clamp(0.0, 0.9);
            final double end =
                ((startMs + itemDurationMs) / totalMs).clamp(start + 0.05, 1.0);

            final subAnim = CurvedAnimation(
              parent: _controller,
              curve: Interval(start, end, curve: AppMotion.curveSpring),
            );

            final double t = subAnim.value.clamp(0.0, 1.08);
            final double clampedT = t.clamp(0.0, 1.0);

            // Slide from +16px right, scale from 0.6 → 1.0
            final double dx = (1.0 - clampedT) * 16.0;
            final double scale = 0.6 + (0.4 * clampedT);

            Widget badge = Transform.translate(
              offset: Offset(dx, 0),
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: clampedT,
                  child: BallBadge(outcome: widget.outcomes[index], size: widget.badgeSize),
                ),
              ),
            );

            if (isLast && clampedT > 0.5) {
              // Lime ring glow on latest ball
              badge = Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.badgeSize * 0.28 + 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryContainer.withValues(alpha: 0.45 * ((clampedT - 0.5) / 0.5)),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: badge,
              );
            }

            return Padding(
              padding: EdgeInsets.only(
                right: index < widget.outcomes.length - 1 ? widget.spacing : 0,
              ),
              child: badge,
            );
          }),
        );
      },
    );
  }
}
