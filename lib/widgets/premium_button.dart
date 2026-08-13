import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/utils/app_colors.dart';
import 'package:shopverse/utils/app_spacing.dart';

enum PremiumButtonVariant {
  primary,
  secondary,
  destructive,
  text,
}

class PremiumButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color backgroundColor;
    Color textColor;
    
    switch (variant) {
      case PremiumButtonVariant.primary:
        backgroundColor = AppColors.primary;
        textColor = Colors.white;
        break;
      case PremiumButtonVariant.secondary:
        backgroundColor = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA);
        textColor = isDark ? Colors.white : Colors.black;
        break;
      case PremiumButtonVariant.destructive:
        backgroundColor = CupertinoColors.destructiveRed.withOpacity(0.1);
        textColor = CupertinoColors.destructiveRed;
        break;
      case PremiumButtonVariant.text:
        backgroundColor = Colors.transparent;
        textColor = AppColors.primary;
        break;
    }

    if (onPressed == null) {
      backgroundColor = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA);
      textColor = CupertinoColors.systemGrey;
    }

    final child = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CupertinoActivityIndicator(
              color: textColor,
              radius: 10,
            ),
          )
        else if (icon != null)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Icon(icon, size: 18, color: textColor),
          ),
        Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: isLoading ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14), // Standard iOS button radius
        ),
        child: child,
      ),
    );
  }
}
