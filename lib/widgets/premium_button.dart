import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_motion.dart';

enum PremiumButtonVariant {
  primary,
  secondary,
  destructive,
  text,
  tonal,
}

class PremiumButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final PremiumButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;

  const PremiumButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = PremiumButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
  });

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = false);
      widget.onPressed!();
    }
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color backgroundColor;
    Color textColor;
    
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        backgroundColor = AppColors.primary;
        textColor = Colors.white;
        break;
      case PremiumButtonVariant.secondary:
        backgroundColor = isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceElevated;
        textColor = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
        break;
      case PremiumButtonVariant.tonal:
        backgroundColor = AppColors.primary.withOpacity(0.15);
        textColor = AppColors.primary;
        break;
      case PremiumButtonVariant.destructive:
        backgroundColor = AppColors.error.withOpacity(0.15);
        textColor = AppColors.error;
        break;
      case PremiumButtonVariant.text:
        backgroundColor = Colors.transparent;
        textColor = AppColors.primary;
        break;
    }

    if (widget.onPressed == null) {
      backgroundColor = isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceElevated;
      textColor = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    }

    final child = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CupertinoActivityIndicator(
              color: textColor,
              radius: 9,
            ),
          )
        else if (widget.icon != null)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Icon(widget.icon, size: 18, color: textColor),
          ),
        Text(
          widget.text,
          style: AppTypography.headline(isDark).copyWith(
            color: textColor,
          ),
        ),
      ],
    );

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.spring,
        child: AnimatedContainer(
          duration: AppMotion.standard,
          curve: AppMotion.easeOut,
          width: widget.isFullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: AppRadius.mRadius,
          ),
          child: child,
        ),
      ),
    );
  }
}
