import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_shadows.dart';
import 'package:shopverse/core/theme/app_motion.dart';

class PremiumCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final bool hasShadow;
  final bool isGlass;

  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.hasShadow = false,
    this.isGlass = false,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onTap != null) {
      setState(() => _isPressed = false);
      widget.onTap!();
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

    Color defaultColor = isDark ? AppColors.darkSurface : AppColors.surface;
    if (widget.isGlass) {
      defaultColor = (isDark ? Colors.black : Colors.white).withValues(
        alpha: 0.65,
      );
    }

    final card = AnimatedContainer(
      duration: AppMotion.standard,
      curve: AppMotion.easeOut,
      margin: widget.margin,
      padding: widget.padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? defaultColor,
        borderRadius: AppRadius.lRadius,
        border: Border.all(
          color: isDark ? AppColors.darkSeparator : AppColors.separator,
          width: 0.5,
        ),
        boxShadow: widget.hasShadow
            ? (isDark ? AppShadows.darkShadow : AppShadows.lightShadow)
            : null,
      ),
      child: widget.child,
    );

    if (widget.onTap == null) {
      return card;
    }

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.spring,
        child: card,
      ),
    );
  }
}
