import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/notification_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifProv = Provider.of<NotificationProvider>(context);
    final notifications = notifProv.notifications;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Notifications'),
            backgroundColor: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.85)
                : AppColors.backgroundColor.withValues(alpha: 0.85),
            border: null,
          ),
          if (notifications.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text(
                  'No notifications yet.',
                  style: AppTypography.title3(
                    isDark,
                  ).copyWith(color: AppColors.textMuted),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final note = notifications[index];
                  IconData icon;
                  Color color;

                  switch (note.type) {
                    case 'order':
                      icon = CupertinoIcons.bag_fill;
                      color = AppColors.success;
                      break;
                    case 'promo':
                      icon = CupertinoIcons.tag_fill;
                      color = AppColors.brandRed;
                      break;
                    case 'wallet':
                      icon = CupertinoIcons.money_dollar_circle_fill;
                      color = AppColors.warning;
                      break;
                    case 'broadcast':
                      icon = CupertinoIcons.speaker_2_fill;
                      color = CupertinoColors.systemPurple;
                      break;
                    default:
                      icon = CupertinoIcons.info_circle_fill;
                      color = AppColors.primary;
                  }

                  return PremiumCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: color, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.title,
                                style: AppTypography.headline(isDark),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                note.body,
                                style: AppTypography.caption(
                                  isDark,
                                ).copyWith(fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                DateFormat('MMM d, h:mm a').format(note.sentAt),
                                style: AppTypography.caption(isDark).copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }, childCount: notifications.length),
              ),
            ),
        ],
      ),
    );
  }
}
