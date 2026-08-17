import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_motion.dart';
import 'package:shopverse/core/theme/app_radius.dart';

enum PremiumIconButtonVariant { primary, secondary, ghost, glass }

class PremiumIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final PremiumIconButtonVariant variant;
  final double size;
  final Color? color;

  const PremiumIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = PremiumIconButtonVariant.secondary,
    this.size = 24.0,
    this.color,
  });

  @override
  State<PremiumIconButton> createState() => _PremiumIconButtonState();
}

class _PremiumIconButtonState extends State<PremiumIconButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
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
    Color iconColor =
        widget.color ??
        (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    switch (widget.variant) {
      case PremiumIconButtonVariant.primary:
        backgroundColor = widget.color ?? AppColors.primary;
        iconColor = Colors.white;
        break;
      case PremiumIconButtonVariant.secondary:
        backgroundColor = isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.surfaceElevated;
        break;
      case PremiumIconButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        break;
      case PremiumIconButtonVariant.glass:
        backgroundColor = (isDark ? Colors.black : Colors.white).withValues(
          alpha: 0.5,
        );
        break;
    }

    if (widget.onPressed == null) {
      backgroundColor = isDark
          ? AppColors.darkSurfaceElevated
          : AppColors.surfaceElevated;
      iconColor = isDark
          ? AppColors.darkTextSecondary
          : AppColors.textSecondary;
    }

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.spring,
        child: AnimatedContainer(
          duration: AppMotion.standard,
          curve: AppMotion.easeOut,
          padding: EdgeInsets.all(widget.size * 0.4),
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(widget.icon, size: widget.size, color: iconColor),
        ),
      ),
    );
  }
}
