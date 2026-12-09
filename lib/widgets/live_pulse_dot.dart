import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Animated radar-ping live indicator dot.
///
/// A solid inner dot at [dotSize] sits on top of a continuously looping
/// scale+fade halo ring, giving the classic "pulsing" live-indicator effect.
/// [color] defaults to [AppColors.secondary] (Emerald Pulse).
/// Use [dotSize] to match the surrounding context (default 8px).
class LivePulseDot extends StatefulWidget {
  final Color color;
  final double dotSize;
  final EdgeInsetsGeometry margin;

  const LivePulseDot({
    super.key,
    this.color = AppColors.secondary,
    this.dotSize = 8.0,
    this.margin = EdgeInsets.zero,
  });

  @override
  State<LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Halo ring: scale 1.0 → 2.4, opacity 0.75 → 0.0
    _scaleAnim = Tween<double>(begin: 1.0, end: 2.4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _opacityAnim = Tween<double>(begin: 0.75, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double haloMax = widget.dotSize * 2.4;
    return Container(
      margin: widget.margin,
      width: haloMax,
      height: haloMax,
      child: RepaintBoundary(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Animated halo ring
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                return Opacity(
                  opacity: _opacityAnim.value.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: Container(
                      width: widget.dotSize,
                      height: widget.dotSize,
                      decoration: BoxDecoration(
                        color: widget.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              },
            ),
            // Solid inner dot
            Container(
              width: widget.dotSize,
              height: widget.dotSize,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.7),
                    blurRadius: widget.dotSize * 0.9,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
