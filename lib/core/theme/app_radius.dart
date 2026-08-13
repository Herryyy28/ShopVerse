import 'package:flutter/material.dart';

class AppRadius {
  static const double xs = 8.0;
  static const double s = 12.0;   // Normal controls
  static const double m = 16.0;   // Cards
  static const double l = 20.0;   // Large cards
  static const double xl = 24.0;  // Heroes
  static const double xxl = 28.0; // Sheets
  static const double pill = 999.0; // Pills/chips
  
  static final BorderRadius xsRadius = BorderRadius.circular(xs);
  static final BorderRadius sRadius = BorderRadius.circular(s);
  static final BorderRadius mRadius = BorderRadius.circular(m);
  static final BorderRadius lRadius = BorderRadius.circular(l);
  static final BorderRadius xlRadius = BorderRadius.circular(xl);
  static final BorderRadius xxlRadius = BorderRadius.circular(xxl);
  static final BorderRadius pillRadius = BorderRadius.circular(pill);
}
