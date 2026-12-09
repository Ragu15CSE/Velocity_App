import 'package:flutter/material.dart';
import '../theme/app_motion.dart';

/// Reusable Odometer Text component that animates changing digits vertically.
/// Old digit slides up and fades out (0 -> -100%), new digit slides up from
/// bottom (+100% -> 0) over [duration] (default 200ms).
class AnimatedOdometerText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final TextAlign textAlign;

  const AnimatedOdometerText({
    super.key,
    required this.text,
    this.style,
    this.duration = AppMotion.durationOdometer,
    this.curve = AppMotion.curveStandard,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final characters = text.split('');

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: List.generate(characters.length, (index) {
        final char = characters[index];
        final isDigit = RegExp(r'[0-9]').hasMatch(char);

        if (!isDigit) {
          // Non-digit characters (e.g. '/', '.', ' ', 'v') render statically
          return Text(
            char,
            style: style,
            textAlign: textAlign,
          );
        }

        return _SingleCharOdometer(
          char: char,
          style: style,
          duration: duration,
          curve: curve,
        );
      }),
    );
  }
}

class _SingleCharOdometer extends StatelessWidget {
  final String char;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;

  const _SingleCharOdometer({
    required this.char,
    required this.style,
    required this.duration,
    required this.curve,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: curve,
        switchOutCurve: curve,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.center,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey(char);

          if (isIncoming) {
            // New digit slides up from bottom (+1.0 -> 0.0) with fade in
            final inOffset = Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(animation);

            return SlideTransition(
              position: inOffset,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          } else {
            // Old digit slides up and out (0.0 -> -1.0) with fade out
            final outOffset = Tween<Offset>(
              begin: const Offset(0.0, -1.0),
              end: Offset.zero,
            ).animate(animation);

            return SlideTransition(
              position: outOffset,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          }
        },
        child: Text(
          char,
          key: ValueKey(char),
          style: style,
        ),
      ),
    );
  }
}
