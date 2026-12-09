import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class BallBadge extends StatelessWidget {
  final String outcome;
  final double size;
  final bool isSelected;

  const BallBadge({
    super.key,
    required this.outcome,
    this.size = 28,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BoxBorder? border;
    List<BoxShadow>? shadows;

    if (outcome == '6' || outcome == '4') {
      bg = AppColors.primaryContainer;
      fg = AppColors.onPrimaryContainer;
      shadows = [
        BoxShadow(
          color: AppColors.primaryContainer.withValues(alpha: 0.35),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ];
    } else if (outcome == 'W' || outcome == 'w') {
      bg = AppColors.errorContainer;
      fg = Colors.white;
      shadows = [
        BoxShadow(
          color: AppColors.errorContainer.withValues(alpha: 0.4),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ];
    } else if (outcome == '•' || outcome == '0') {
      bg = AppColors.surfaceContainerLowest;
      fg = AppColors.outline;
      border = Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.2));
    } else {
      bg = AppColors.surfaceContainerHigh;
      fg = AppColors.primary;
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: border,
        boxShadow: shadows,
      ),
      child: Text(
        outcome,
        style: AppTypography.scoreDisplay(
          color: fg,
          fontSize: size * 0.45,
        ),
      ),
    );
  }
}
