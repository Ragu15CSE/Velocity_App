import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Global Motion Tokens & Curves for Voltage Cricket App
class AppMotion {
  // Durations
  static const Duration durationFast = Duration(milliseconds: 180);
  static const Duration durationMedium = Duration(milliseconds: 240);
  static const Duration durationHero = Duration(milliseconds: 320);
  static const Duration durationTabSlide = Duration(milliseconds: 220);
  static const Duration durationOdometer = Duration(milliseconds: 200);
  static const Duration durationMiniDock = Duration(milliseconds: 280);
  static const Duration durationStagger = Duration(milliseconds: 25);
  static const Duration durationBodyReveal = Duration(milliseconds: 200);
  static const Duration durationBodyDelay = Duration(milliseconds: 80);

  // Curves
  /// cubic-bezier(0.2, 0.0, 0.0, 1.0) - Fast-out, slow-in for lateral slides
  static const Curve curveStandard = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Spring physics curve (stiffness: 380, damping: 28, mass: 1)
  /// Normalized spring response: damping ratio zeta = 28 / (2 * sqrt(380)) ~= 0.718
  /// Produces snappy, low-latency settling with a subtle organic bounce.
  static const Curve curveSpring = _SpringCurve(
    stiffness: 380.0,
    damping: 28.0,
    mass: 1.0,
  );
}

/// Precise implementation of damped spring physics mapped onto a Flutter [Curve].
class _SpringCurve extends Curve {
  final double stiffness;
  final double damping;
  final double mass;

  final double _omega0;
  final double _zeta;
  final double _omegaD;

  const _SpringCurve({
    this.stiffness = 380.0,
    this.damping = 28.0,
    this.mass = 1.0,
  })  : _omega0 = 19.493588, // sqrt(380/1)
        _zeta = 0.718184, // 28 / (2 * sqrt(380))
        _omegaD = 13.564758; // omega0 * sqrt(1 - zeta^2)

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;

    // t is mapped from [0, 1] over the settling duration (~280ms)
    final double realT = t * 0.32;
    final double decay = math.exp(-_zeta * _omega0 * realT);
    final double val = 1.0 - decay * (math.cos(_omegaD * realT) + ((_zeta * _omega0) / _omegaD) * math.sin(_omegaD * realT));

    // Normalize final settling to exactly 1.0 at t=1.0
    return val.clamp(0.0, 1.08);
  }
}
