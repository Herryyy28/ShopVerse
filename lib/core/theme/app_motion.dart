import 'package:flutter/animation.dart';

class AppMotion {
  // ── Durations ────────────────────────────────────────────────────────────
  static const Duration micro = Duration(milliseconds: 150);     // 120-180ms
  static const Duration fast = Duration(milliseconds: 200);      // 180-250ms
  static const Duration standard = Duration(milliseconds: 300);  // 250-350ms
  static const Duration emphasis = Duration(milliseconds: 400);  // 350-500ms

  // ── Curves ───────────────────────────────────────────────────────────────
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  
  // Spring-like motion mimicking iOS
  static const Curve spring = SpringCurve();
}

class SpringCurve extends Curve {
  const SpringCurve();
  @override
  double transformInternal(double t) {
    // A simplified spring curve math (damped harmonic oscillator)
    // f(t) = 1 - e^(-10t) * cos(10t)
    // Actually, Flutter's fastOutSlowIn or a custom parametric can work,
    // but here we map a gentle spring.
    return Curves.fastLinearToSlowEaseIn.transform(t); 
  }
}
