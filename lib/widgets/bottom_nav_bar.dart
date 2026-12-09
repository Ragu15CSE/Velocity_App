import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';
import 'live_pulse_dot.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  static const List<_NavItemData> _items = [
    _NavItemData(
      icon: Icons.sensors_rounded,
      label: 'LIVE',
      tooltip: 'Live Matches',
      hasLiveDot: true,
    ),
    _NavItemData(
      icon: Icons.sports_cricket_rounded,
      label: 'MATCH',
      tooltip: 'Match Center',
    ),
    _NavItemData(
      icon: Icons.leaderboard_rounded,
      label: 'TABLE',
      tooltip: 'Standings',
    ),
    _NavItemData(
      icon: Icons.calendar_today_rounded,
      label: 'FIXTURES',
      tooltip: 'Fixtures',
    ),
    _NavItemData(
      icon: Icons.insights_rounded,
      label: 'STATS',
      tooltip: 'Player Stats',
    ),
  ];

  double _slideDirection = 1.0;

  @override
  void didUpdateWidget(BottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _slideDirection = widget.currentIndex > oldWidget.currentIndex ? 1.0 : -1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final validIndex = widget.currentIndex.clamp(0, _items.length - 1);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xE6141C24), // #141c24/90
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(_items.length, (index) {
                  final item = _items[index];
                  final isSelected = validIndex == index;

                  return _NavItem(
                    key: ValueKey(item.label),
                    item: item,
                    isSelected: isSelected,
                    slideDirection: _slideDirection,
                    onTap: () => widget.onTap(index),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final _NavItemData item;
  final bool isSelected;
  final double slideDirection;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.slideDirection,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late final AnimationController _hopController;
  late final Animation<double> _iconScaleAnim;
  late final Animation<double> _iconHopYAnim;
  late final Animation<double> _iconTiltAnim;
  late final Animation<double> _labelSlideAnim;

  @override
  void initState() {
    super.initState();
    _hopController = AnimationController(
      vsync: this,
      duration: AppMotion.durationHero, // 320ms
      value: widget.isSelected ? 1.0 : 0.0,
    );

    // Icon scales 0.88 -> 1.22 -> 1.0
    _iconScaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.88, end: 1.22)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.22, end: 1.0)
            .chain(CurveTween(curve: AppMotion.curveSpring)),
        weight: 58,
      ),
    ]).animate(_hopController);

    // Icon hops upward 0 -> -4px -> 0
    _iconHopYAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -4.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -4.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 58,
      ),
    ]).animate(_hopController);

    // Icon tilts 0 -> +0.15 rad -> 0 (multiplied by slideDirection)
    _iconTiltAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 0.15)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.15, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 58,
      ),
    ]).animate(_hopController);

    // Label slides in and fades in over the first 80% of the hop
    _labelSlideAnim = CurvedAnimation(
      parent: _hopController,
      curve: const Interval(0.0, 0.82, curve: AppMotion.curveStandard),
    );
  }

  @override
  void didUpdateWidget(_NavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _hopController.forward(from: 0.0);
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _hopController.reset();
    }
  }

  @override
  void dispose() {
    _hopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.isSelected;
    final item = widget.item;

    return Semantics(
      label: item.tooltip,
      selected: isSelected,
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _isPressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: _isPressed ? 0.82 : 1.0,
            duration: const Duration(milliseconds: 120),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              height: 40,
              padding: isSelected
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
                  : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? AppColors.primaryContainer.withValues(alpha: 0.35)
                        : Colors.transparent,
                    blurRadius: isSelected ? 12 : 0,
                    spreadRadius: isSelected ? 1 : 0,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (item.hasLiveDot) ...[
                    LivePulseDot(
                      color: isSelected
                          ? AppColors.onPrimaryContainer
                          : AppColors.secondary,
                      dotSize: 5,
                      margin: const EdgeInsets.only(right: 5),
                    ),
                  ],
                  AnimatedBuilder(
                    animation: _hopController,
                    builder: (context, child) {
                      if (!isSelected) return child!;
                      return Transform.translate(
                        offset: Offset(0, _iconHopYAnim.value),
                        child: Transform.rotate(
                          angle: _iconTiltAnim.value * widget.slideDirection,
                          child: Transform.scale(
                            scale: _iconScaleAnim.value,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Icon(
                      item.icon,
                      size: 19,
                      color: isSelected
                          ? AppColors.onPrimaryContainer
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                  ClipRect(
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.centerLeft,
                      child: isSelected
                          ? SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const NeverScrollableScrollPhysics(),
                              child: AnimatedBuilder(
                                animation: _labelSlideAnim,
                                builder: (context, child) {
                                  final t = _labelSlideAnim.value;
                                  final dx = (1.0 - t) * -12.0 * widget.slideDirection;
                                  return Opacity(
                                    opacity: t.clamp(0.0, 1.0),
                                    child: Transform.translate(
                                      offset: Offset(dx, 0),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(width: 5),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      style: AppTypography.labelSm(
                                        color: AppColors.onPrimaryContainer,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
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

class _NavItemData {
  final IconData icon;
  final String label;
  final String tooltip;
  final bool hasLiveDot;

  const _NavItemData({
    required this.icon,
    required this.label,
    required this.tooltip,
    this.hasLiveDot = false,
  });
}
