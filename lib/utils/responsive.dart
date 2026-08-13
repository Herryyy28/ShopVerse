import 'package:flutter/material.dart';

class Responsive {
  final BuildContext context;
  Responsive(this.context);

  static Responsive of(BuildContext context) => Responsive(context);

  double get width => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;

  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 1024;
  bool get isDesktop => width >= 1024;

  double wp(double percent) => width * (percent / 100);
  double hp(double percent) => height * (percent / 100);

  double sp(double size) {
    // Scale text based on screen width relative to standard mobile (375)
    double scale = width / 375.0;
    if (isDesktop) {
      return size * 1.25;
    } else if (isTablet) {
      return size * 1.15;
    }
    return size * scale.clamp(0.85, 1.15);
  }
}
