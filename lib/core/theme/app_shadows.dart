import 'package:flutter/material.dart';

class AppShadows {
  // Use minimal shadows. Prefer surface contrast + subtle border + soft shadow.
  static const List<BoxShadow> lightShadow = [
    BoxShadow(
      color: Color(0x08000000), // Very subtle 3% opacity black
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Color(0x0C000000), // Subtle 5% opacity black
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];
  
  // Dark mode typically relies on borders/elevation rather than shadows, but we keep this for consistency
  static const List<BoxShadow> darkShadow = [
    BoxShadow(
      color: Color(0x22000000), 
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
  ];
}
