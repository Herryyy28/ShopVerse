import 'package:flutter/material.dart';

class AppColors {
  // ── Brand Core ───────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1474C6); // Strong E-Commerce Blue
  static const Color secondary = Color(0xFF0F5A9A); // For secondary actions
  static const Color accent = Color(0xFFFF9900); // Call to action
  
  // ── Backgrounds & Surfaces (Light) ─────────────────────────────────────────
  static const Color background = Color(0xFFF4F6F8); // Clean light grey
  static const Color surface = Colors.white; 
  static const Color surfaceElevated = Color(0xFFF0F0F3); // slightly tinted
  
  // ── Backgrounds & Surfaces (Dark) ──────────────────────────────────────────
  static const Color darkBackground = Color(0xFF121212); // Deep charcoal
  static const Color darkSurface = Color(0xFF1E1E1E); // Elevated surface
  static const Color darkSurfaceElevated = Color(0xFF2C2C2E);

  // ── Text & Typography (Light) ─────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF111827); // Near-black
  static const Color textSecondary = Color(0xFF6B7280); // Cool muted grey
  static const Color textTertiary = Color(0xFF9CA3AF); 
  
  // ── Text & Typography (Dark) ──────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextTertiary = Color(0xFF6B7280);

  // ── Separators & Borders ──────────────────────────────────────────────────
  static const Color separator = Color(0xFFE5E5EA);
  static const Color darkSeparator = Color(0xFF38383A);

  // ── Semantic Status Colors ───────────────────────────────────────────────
  static const Color success = Color(0xFF34C759); // iOS-like green
  static const Color warning = Color(0xFFFF9500); // iOS-like orange
  static const Color error = Color(0xFFFF3B30); // iOS-like red
  static const Color info = Color(0xFF007AFF); // iOS-like blue

  // ── Specialized Accents (5%) ─────────────────────────────────────────────
  static const Color discount = Color(0xFFFF3B30); // Vibrant red for sales
  static const Color aiAccent = Color(0xFFBF5AF2); // Purple for AI
  static const Color deliveryAccent = Color(0xFF34C759); // Green for delivery

  // ── Specific Gradients ───────────────────────────────────────────────────
  static const LinearGradient aiGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFBF5AF2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // ── Compatibility & Aliases ──────────────────────────────────────────────
  static const Color backgroundColor = background;
  static const Color surfaceColor = surface;
  static const Color surface2 = surfaceElevated;
  static const Color darkSurface2 = darkSurfaceElevated;
  static const Color darkCard = darkSurface;
  static const Color border = separator;
  static const Color borderDark = darkSeparator;
  static const Color brandRed = Color(0xFFE23744);
  static const Color brandRedLight = Color(0xFFFFEBEE);
  static const Color primaryLight = Color(0xFFEEEEFF);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color infoLight = Color(0xFFE3F2FD);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color blinkitYellow = Color(0xFFF7B731);
  static const Color blinkitYellowLight = Color(0xFFFFF9E6);
  static const Color accentGreen = Color(0xFF20BF6B);
  static const Color accentGreenLight = Color(0xFFE8F8F0);
  static const Color textMuted = textSecondary;
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1474C6), Color(0xFF268DE4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient primaryGradient = heroGradient;
}
