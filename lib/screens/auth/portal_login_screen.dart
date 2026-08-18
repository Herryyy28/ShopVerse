import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_spacing.dart';
import 'package:shopverse/core/theme/app_shadows.dart';
import 'package:shopverse/core/theme/app_motion.dart';
import 'package:shopverse/core/theme/app_typography.dart';

class PortalLoginScreen extends StatefulWidget {
  final int initialPage;

  const PortalLoginScreen({super.key, this.initialPage = 0});

  @override
  State<PortalLoginScreen> createState() => _PortalLoginScreenState();
}

class _PortalLoginScreenState extends State<PortalLoginScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ── Portal role definitions ──────────────────────────────────────────────
  static const _roles = [
    _PortalRole(
      index: 0,
      title: 'Delivery',
      subtitle: 'Delivery Partner Login',
      description: 'Manage deliveries & track orders',
      icon: Icons.local_shipping_rounded,
      accentColor: Color(0xFF38A169),
      roleName: 'delivery',
      demoEmail: 'delivery@demo.com',
      buttonLabel: 'Login as Delivery Partner',
    ),
    _PortalRole(
      index: 1,
      title: 'Seller',
      subtitle: 'Seller Partner Login',
      description: 'Manage your store & products',
      icon: Icons.storefront_rounded,
      accentColor: Color(0xFFDD6B20),
      roleName: 'seller',
      demoEmail: 'seller@demo.com',
      buttonLabel: 'Login as Seller',
    ),
    _PortalRole(
      index: 2,
      title: 'Admin',
      subtitle: 'Admin Login',
      description: 'Platform management & controls',
      icon: Icons.admin_panel_settings_rounded,
      accentColor: Color(0xFFE53E3E),
      roleName: 'admin',
      demoEmail: 'admin@demo.com',
      buttonLabel: 'Login as Admin',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.2 : AppSpacing.xl;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(hPad),
            _buildTopSwitcher(hPad),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _roles.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return _buildSlideWrapper(
                    hPad,
                    _PortalLoginSlide(role: _roles[index]),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, AppSpacing.xs, hPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Portal Login',
            style: AppTypography.title1(false),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Choose your workspace',
            style: AppTypography.subheadline(false),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildSlideWrapper(double hPad, Widget child) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.elevatedShadow,
          border: Border.all(color: AppColors.separator, width: 0.5),
        ),
        child: child,
      ),
    );
  }

  Widget _buildTopSwitcher(double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, AppSpacing.xl),
      child: Container(
        height: 56,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Row(
          children: _roles.map((role) {
            return Expanded(
              child: _buildSwitchOption(
                role.index,
                role.title,
                role.icon,
                role.accentColor,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSwitchOption(
      int index, String title, IconData icon, Color accentColor) {
    final isActive = _currentPage == index;
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: AppMotion.standard,
          curve: AppMotion.easeInOut,
        );
      },
      child: AnimatedContainer(
        duration: AppMotion.fast,
        decoration: BoxDecoration(
          color: isActive ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.s),
          boxShadow: isActive ? AppShadows.lightShadow : [],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isActive ? accentColor : AppColors.textTertiary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.xxs + 2),
              Flexible(
                child: Text(
                  title,
                  style: AppTypography.footnote(false).copyWith(
                    color: isActive
                        ? AppColors.textPrimary
                        : AppColors.textTertiary,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Role Data Model ────────────────────────────────────────────────────────

class _PortalRole {
  final int index;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String roleName;
  final String demoEmail;
  final String buttonLabel;

  const _PortalRole({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.roleName,
    required this.demoEmail,
    required this.buttonLabel,
  });
}

// ── Reusable Login Slide ───────────────────────────────────────────────────

class _PortalLoginSlide extends StatefulWidget {
  final _PortalRole role;

  const _PortalLoginSlide({required this.role});

  @override
  State<_PortalLoginSlide> createState() => _PortalLoginSlideState();
}

class _PortalLoginSlideState extends State<_PortalLoginSlide> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _isLoading = false;
  String? _focusedField;

  _PortalRole get role => widget.role;

  void _onSuccess() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _showError('Please enter email and password');
      return;
    }
    setState(() => _isLoading = true);
    final error = await context
        .read<AuthProvider>()
        .signIn(email, password, role: role.roleName);
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) {
        _showError(error);
      } else {
        _onSuccess();
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.warning_amber_rounded,
            color: Colors.white, size: 18),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(msg,
            style: AppTypography.footnote(false).copyWith(color: Colors.white))),
      ]),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sRadius),
      margin: const EdgeInsets.all(AppSpacing.m),
    ));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Role Header ──
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: role.accentColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(role.icon, color: role.accentColor, size: 24),
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.subtitle,
                    style: AppTypography.headline(false).copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    role.description,
                    style: AppTypography.caption(false),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // ── Email Field ──
        _inputField(
          controller: _emailController,
          hint: '${role.title} Email',
          icon: Icons.email_outlined,
          fieldKey: '${role.roleName}_email',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppSpacing.m),

        // ── Password Field ──
        _passwordField(hint: 'Password'),
        const SizedBox(height: AppSpacing.xs),

        // ── Forgot Password ──
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
            child: Text('Forgot password?',
                style: AppTypography.footnote(false).copyWith(
                    color: role.accentColor,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: AppSpacing.m),

        // ── Login Button ──
        GestureDetector(
          onTap: _isLoading ? null : _login,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: role.accentColor,
              borderRadius: BorderRadius.circular(AppRadius.s),
              boxShadow: [
                BoxShadow(
                    color: role.accentColor.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6))
              ],
            ),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation(Colors.white)))
                  : Text(role.buttonLabel,
                      style: AppTypography.headline(false).copyWith(
                          color: Colors.white, fontSize: 15)),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),

        // ── Demo Account Hint ──
        Center(
          child: GestureDetector(
            onTap: () {
              _emailController.text = role.demoEmail;
              _passwordController.text = 'demo123';
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: role.accentColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: role.accentColor, size: 14),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    'Demo: ${role.demoEmail}',
                    style: AppTypography.caption(false).copyWith(
                        color: role.accentColor, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Input Widgets ────────────────────────────────────────────────────────

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String fieldKey,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isFocused = _focusedField == fieldKey;
    return AnimatedContainer(
      duration: AppMotion.fast,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: Border.all(
          color: isFocused ? role.accentColor : AppColors.separator,
          width: isFocused ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: AppTypography.callout(false).copyWith(fontSize: 15),
        onTap: () => setState(() => _focusedField = fieldKey),
        onEditingComplete: () => setState(() => _focusedField = null),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTypography.callout(false)
              .copyWith(fontSize: 15, color: AppColors.textTertiary),
          prefixIcon: Icon(icon,
              color: isFocused ? role.accentColor : AppColors.textTertiary,
              size: 22),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _passwordField({required String hint}) {
    final isFocused = _focusedField == '${role.roleName}_password';
    return AnimatedContainer(
      duration: AppMotion.fast,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: Border.all(
          color: isFocused ? role.accentColor : AppColors.separator,
          width: isFocused ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: !_showPassword,
        style: AppTypography.callout(false).copyWith(fontSize: 15),
        onTap: () =>
            setState(() => _focusedField = '${role.roleName}_password'),
        onEditingComplete: () => setState(() => _focusedField = null),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTypography.callout(false)
              .copyWith(fontSize: 15, color: AppColors.textTertiary),
          prefixIcon: Icon(Icons.lock_outline_rounded,
              color: isFocused ? role.accentColor : AppColors.textTertiary,
              size: 22),
          suffixIcon: IconButton(
            icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textTertiary,
                size: 20),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}
