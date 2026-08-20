import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/providers/theme_provider.dart';
import 'package:shopverse/providers/order_provider.dart';
import 'package:shopverse/providers/wishlist_provider.dart';
import 'package:shopverse/providers/wallet_provider.dart';
import 'package:shopverse/screens/profile/orders_screen.dart';
import 'package:shopverse/screens/profile/wishlist_screen.dart';
import 'package:shopverse/screens/profile/notifications_screen.dart';
import 'package:shopverse/screens/profile/edit_profile_screen.dart';
import 'package:shopverse/screens/profile/wallet_screen.dart';

import 'package:shopverse/screens/admin/admin_dashboard.dart';
import 'package:shopverse/screens/seller/seller_dashboard.dart';
import 'package:shopverse/screens/core/chat_screen.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/widgets/custom_button.dart';
import 'package:shopverse/screens/shop/video_feed_screen.dart';
import 'package:shopverse/screens/profile/referral_screen.dart';
import 'package:shopverse/screens/profile/avatar_preview_screen.dart';
import 'package:shopverse/screens/profile/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!authProvider.isAuthenticated || user == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_off_outlined,
                    size: 56,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Session Expired',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please login again to access your profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Go to Login',
                  onPressed: () => authProvider.logout(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isAdmin = user.role == 'admin';
    final isSeller = user.role == 'vendor' || user.role == 'seller';

    final orderProv = Provider.of<OrderProvider>(context);
    final wishlistProv = Provider.of<WishlistProvider>(context);
    final walletProv = Provider.of<WalletProvider>(context);

    final int liveOrdersCount = orderProv.orders.length;
    final int liveWishlistCount = wishlistProv.itemCount;
    final String liveWalletBalance =
        '₹${walletProv.balance.toStringAsFixed(0)}';

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Gradient Hero Header ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 200,
                  decoration: const BoxDecoration(
                    gradient: AppColors.heroGradient,
                  ),
                ),
                Positioned(
                  top: 52,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      const Text(
                        'My Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const Spacer(),
                      _HeaderAction(
                        icon: Icons.settings_outlined,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Profile card overlapping the gradient
                Positioned(
                  bottom: -72,
                  left: 16,
                  right: 16,
                  child: _ProfileHeaderCard(
                    user: user,
                    isAdmin: isAdmin,
                    isSeller: isSeller,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),

          // ── Spacer for the overlapping card ──────────────────────────────
          const SliverToBoxAdapter(child: SizedBox(height: 88)),

          // ── Stats row ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Row(
                children: [
                  _StatBox(
                    label: 'Orders',
                    value: '$liveOrdersCount',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.primary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const OrdersScreen()),
                    ),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    label: 'Wishlist',
                    value: '$liveWishlistCount',
                    icon: Icons.favorite_border_rounded,
                    color: AppColors.brandRed,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WishlistScreen()),
                    ),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    label: 'Wallet',
                    value: liveWalletBalance,
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.accentGreen,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WalletScreen()),
                    ),
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // ── Account Section ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              label: 'ACCOUNT',
              isDark: isDark,
              children: [
                _MenuItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Edit Profile',
                  iconBg: AppColors.primaryLight,
                  iconColor: AppColors.primary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  ),
                ),
                _ThemeToggleItem(),
                _MenuItem(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  iconBg: AppColors.warningLight,
                  iconColor: AppColors.warning,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                ),
                _MenuItem(
                  icon: Icons.support_agent_rounded,
                  label: 'Help & Support',
                  iconBg: AppColors.infoLight,
                  iconColor: AppColors.info,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChatScreen(
                        receiverId: 'admin',
                        receiverName: 'ShopVerse Support',
                      ),
                    ),
                  ),
                ),
                _MenuItem(
                  icon: Icons.info_outline_rounded,
                  label: 'About ShopVerse',
                  iconBg: AppColors.surface2,
                  iconColor: AppColors.textSecondary,
                  onTap: () {},
                  isLast: true,
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Rewards & Gaming Section ──────────────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              label: 'REWARDS & GAMING',
              isDark: isDark,
              children: [
                _MenuItem(
                  icon: Icons.share_rounded,
                  label: 'Referral Rewards',
                  iconBg: AppColors.primaryLight,
                  iconColor: AppColors.primary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReferralScreen()),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── AI Studio Section ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              label: 'AI FIT & STUDIO',
              isDark: isDark,
              children: [
                _MenuItem(
                  icon: Icons.face_unlock_outlined,
                  label: 'My Avatar Closet',
                  iconBg: const Color(0xFFE3F2FD),
                  iconColor: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AvatarPreviewScreen(),
                    ),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Social Shopping Section ───────────────────────────────────────
          SliverToBoxAdapter(
            child: _SectionCard(
              label: 'SOCIAL & SMART SHOPPING',
              isDark: isDark,
              children: [
                _MenuItem(
                  icon: Icons.play_circle_outline_rounded,
                  label: 'Video Commerce Feed',
                  iconBg: const Color(0xFFFCE4EC),
                  iconColor: Colors.redAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VideoFeedScreen()),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),

          if (isAdmin || isSeller) ...[
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _RoleDashboardCard(
                  isAdmin: isAdmin,
                  vendorId: user.uid,
                  isDark: isDark,
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Logout ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () => _showLogoutDialog(context, authProvider),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF2A1A1A)
                        : AppColors.brandRedLight,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.brandRed.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.brandRed,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Log Out',
                          style: TextStyle(
                            color: AppColors.brandRed,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.brandRed,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.brandRed),
            SizedBox(width: 10),
            Text('Log Out?', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        content: const Text(
          'Are you sure you want to log out of your account?',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Future.delayed(const Duration(milliseconds: 150), () {
                auth.logout();
              });
            },
            child: const Text(
              'Log Out',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-Widgets ────────────────────────────────────────────────────────────────

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  final dynamic user;
  final bool isAdmin, isSeller, isDark;
  const _ProfileHeaderCard({
    required this.user,
    required this.isAdmin,
    required this.isSeller,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final String roleLabel = isAdmin
        ? 'Admin'
        : (isSeller ? 'Seller' : 'Gold Member');
    final Color roleBg = isAdmin
        ? AppColors.blinkitYellowLight
        : (isSeller ? AppColors.infoLight : AppColors.accentGreenLight);
    final Color roleColor = isAdmin
        ? Colors.orange[800]!
        : (isSeller ? AppColors.info : AppColors.accentGreen);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: CircleAvatar(
                  radius: 34,
                  backgroundImage: NetworkImage(
                    user.profileImageUrl ??
                        'https://ui-avatars.com/api/?name=${user.name}&background=5B61F4&color=fff',
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: roleBg,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    roleLabel,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: roleColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isAdmin
                            ? 'Store Manager'
                            : (isSeller ? 'Verified Seller' : 'Gold Member'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isDark;
  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String label;
  final List<Widget> children;
  final bool isDark;
  const _SectionCard({
    required this.label,
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoListSection.insetGrouped(
      header: Text(label, style: const TextStyle(fontSize: 13)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      backgroundColor: Colors.transparent,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      children: children,
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconBg, iconColor;
  final VoidCallback onTap;
  final bool isLast;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.iconBg,
    required this.iconColor,
    required this.onTap,
    this.isLast = false, // Kept for compatibility but not strictly needed
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return CupertinoListTile(
      leadingSize: 28,
      leading: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16, color: iconColor),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 17,
        ),
      ),
      trailing: const CupertinoListTileChevron(),
      onTap: onTap,
    );
  }
}

class _ThemeToggleItem extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    return CupertinoListTile(
      leadingSize: 28,
      leading: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          isDark ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
          size: 16,
          color: AppColors.primary,
        ),
      ),
      title: Text(
        'Dark Mode',
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontSize: 17,
        ),
      ),
      trailing: CupertinoSwitch(
        value: isDark,
        onChanged: (v) => themeProvider.toggleTheme(v),
        activeTrackColor: CupertinoColors.activeGreen,
      ),
    );
  }
}

class _RoleDashboardCard extends StatelessWidget {
  final bool isAdmin, isDark;
  final String vendorId;
  const _RoleDashboardCard({
    required this.isAdmin,
    required this.isDark,
    required this.vendorId,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = isAdmin
        ? const LinearGradient(
            colors: [Color(0xFFFF8C00), Color(0xFFFF4500)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
    final label = isAdmin ? 'Admin Dashboard' : 'Seller Dashboard';
    final sub = isAdmin
        ? 'Manage store, users & analytics'
        : 'Manage listings, orders & sales';
    final icon = isAdmin
        ? Icons.admin_panel_settings_rounded
        : Icons.storefront_rounded;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => isAdmin
              ? const AdminDashboard()
              : const SellerDashboard(),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: (isAdmin ? Colors.orange : AppColors.primary).withValues(
                alpha: 0.35,
              ),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
