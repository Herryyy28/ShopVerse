import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/core/theme/app_motion.dart';
import 'premium_icon_button.dart';

class PremiumSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    bool isScrollable = true,
    bool isDismissible = true,
    double? initialChildSize,
    double? maxChildSize,
    double? minChildSize,
    List<Widget>? trailingActions,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true, // required for DraggableScrollableSheet
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      elevation: 0,
      useSafeArea: true,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: AppMotion.standard,
      )..drive(CurveTween(curve: AppMotion.spring)),
      builder: (context) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: DraggableScrollableSheet(
            initialChildSize: initialChildSize ?? 0.5,
            minChildSize: minChildSize ?? 0.25,
            maxChildSize: maxChildSize ?? 0.9,
            expand: false,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xxl),
                  ),
                ),
                child: Column(
                  children: [
                    // Grabber
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 12, bottom: 8),
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSeparator : AppColors.separator,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                    
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: AppTypography.title2(isDark),
                            ),
                          ),
                          if (trailingActions != null)
                            ...trailingActions
                          else
                            PremiumIconButton(
                              icon: Icons.close_rounded,
                              variant: PremiumIconButtonVariant.secondary,
                              onPressed: () => Navigator.pop(context),
                            ),
                        ],
                      ),
                    ),
                    
                    Divider(
                      height: 1, 
                      thickness: 0.5,
                      color: isDark ? AppColors.darkSeparator : AppColors.separator,
                    ),

                    // Body
                    Expanded(
                      child: isScrollable
                          ? ListView(
                              controller: scrollController,
                              padding: const EdgeInsets.all(24),
                              children: [child],
                            )
                          : Padding(
                              padding: const EdgeInsets.all(24),
                              child: child,
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
