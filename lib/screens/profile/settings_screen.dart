import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/widgets/premium_card.dart';
import 'package:shopverse/widgets/premium_button.dart';
import 'package:shopverse/providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _biometrics = true;
  bool _notifications = true;
  bool _memoryEnabled = true;
  bool _aiPredictions = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProv = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Settings'),
            backgroundColor: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.85)
                : AppColors.backgroundColor.withValues(alpha: 0.85),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'APP PREFERENCES',
                    style: AppTypography.caption(
                      isDark,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Dark Mode switcher
                  _buildSettingCard(
                    icon: CupertinoIcons.moon_stars_fill,
                    title: 'Dark Theme Mode',
                    subtitle: 'Enable premium dark aesthetics',
                    trailing: CupertinoSwitch(
                      value: isDark,
                      activeTrackColor: AppColors.primary,
                      onChanged: (val) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Theme switched!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Push notifications options
                  _buildSettingCard(
                    icon: CupertinoIcons.bell_fill,
                    title: 'Push Notifications',
                    subtitle: 'Alerts on deals and pantry expiry',
                    trailing: CupertinoSwitch(
                      value: _notifications,
                      activeTrackColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _notifications = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Phase 13: Shopping Memory Settings
                  Text(
                    'SHOPPING MEMORY & AI',
                    style: AppTypography.caption(
                      isDark,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: CupertinoIcons.memories,
                    title: 'Remember My Preferences',
                    subtitle: 'ShopVerse AI learns your style and sizes',
                    trailing: CupertinoSwitch(
                      value: _memoryEnabled,
                      activeTrackColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _memoryEnabled = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSettingCard(
                    icon: CupertinoIcons.sparkles,
                    title: 'AI Buy Again Predictions',
                    subtitle: 'Predicts when you run out of essentials',
                    trailing: CupertinoSwitch(
                      value: _aiPredictions,
                      activeTrackColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _aiPredictions = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'SECURITY',
                    style: AppTypography.caption(
                      isDark,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Biometric Auth lock toggle
                  _buildSettingCard(
                    icon: CupertinoIcons.lock_fill,
                    title: 'Biometric Face ID Lock',
                    subtitle: 'Secure wallet checkouts with biometric locks',
                    trailing: CupertinoSwitch(
                      value: _biometrics,
                      activeTrackColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _biometrics = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'ACCOUNT & HELP',
                    style: AppTypography.caption(
                      isDark,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Account info details
                  _buildSettingCard(
                    icon: CupertinoIcons.info_circle_fill,
                    title: 'About ShopVerse',
                    subtitle: 'Version 2.4.0 (Build 7829)',
                    trailing: const Icon(
                      CupertinoIcons.chevron_forward,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Go to logout
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      color: CupertinoColors.destructiveRed.withValues(
                        alpha: 0.1,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        authProv.logout();
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.square_arrow_right,
                            size: 18,
                            color: CupertinoColors.destructiveRed,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'LOG OUT ACCOUNT',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: CupertinoColors.destructiveRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.headline(isDark)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTypography.caption(isDark)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
