import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_spacing.dart';
import 'package:shopverse/core/theme/app_shadows.dart';
import 'package:shopverse/core/theme/app_motion.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/screens/auth/portal_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _showPassword = false;

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _showPhoneInput = false;
  String? _formattedPhone;

  bool _isLoading = false;
  String? _focusedField;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fadeController = AnimationController(
      vsync: this,
      duration: AppMotion.emphasis,
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: AppMotion.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // ── Auth Actions ────────────────────────────────────────────────────────────
  // Note: We don't need Navigator.popUntil on success here.
  // LoginScreen is the root widget. AuthProvider will update its state,
  // notifyListeners, and main.dart will rebuild to MainScreen.

  Future<void> _emailSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _showError('Please enter email and password');
      return;
    }
    setState(() => _isLoading = true);
    final error = await context
        .read<AuthProvider>()
        .signIn(email, password, role: 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) _showError(error);
    }
  }

  Future<void> _emailSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showError('Please fill all fields');
      return;
    }
    if (password.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }
    setState(() => _isLoading = true);
    final error = await context
        .read<AuthProvider>()
        .signUp(email, password, name, role: 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) _showError(error);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    final error = await context
        .read<AuthProvider>()
        .signInWithGoogle(role: 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) _showError(error);
    }
  }

  Future<void> _sendOtp() async {
    final raw = _phoneController.text.trim();
    if (raw.length < 10) {
      _showError('Enter a valid 10-digit mobile number');
      return;
    }
    final phone = '+91${raw.replaceAll(RegExp(r'\D'), '')}';
    _formattedPhone = phone;
    setState(() => _isLoading = true);
    final error = await context.read<AuthProvider>().signInWithPhone(phone);
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) {
        _showError(error);
      } else {
        setState(() => _otpSent = true);
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.trim().length != 6) {
      _showError('Enter the 6-digit OTP');
      return;
    }
    setState(() => _isLoading = true);
    final error = await context.read<AuthProvider>().verifyOtp(
        _formattedPhone ?? '', _otpController.text.trim(),
        role: 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) _showError(error);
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

  void _navigateToPortal() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const PortalLoginScreen(initialPage: 0),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: AppMotion.easeOut)),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: AppMotion.standard,
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.25 : AppSpacing.xl;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                      horizontal: hPad, vertical: AppSpacing.xl),
                  child: _buildLoginFlow(),
                ),
              ),
            ),
            _buildBusinessPartnerFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginFlow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AppSpacing.s),

        // ── ShopVerse Logo ──
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(AppRadius.l),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.shopping_bag_rounded,
              color: Colors.white, size: 32),
        ),
        const SizedBox(height: AppSpacing.m),
        Text(
          'ShopVerse',
          style: AppTypography.title3(false).copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.xxxl),

        // ── Welcome Header ──
        Text(
          'Welcome Back!',
          style: AppTypography.title1(false).copyWith(
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Sign in to continue shopping',
          style: AppTypography.subheadline(false),
        ),
        const SizedBox(height: AppSpacing.xxxl),

        // ── Tab Toggle ──
        _buildTabToggle(),
        const SizedBox(height: AppSpacing.xl),

        // ── Form ──
        AnimatedSize(
          duration: AppMotion.standard,
          curve: AppMotion.easeInOut,
          child: _tabController.index == 0
              ? _buildSignInTab()
              : _buildSignUpTab(),
        ),

        const SizedBox(height: AppSpacing.xxl),
        _divider('OR CONTINUE WITH'),
        const SizedBox(height: AppSpacing.xl),

        // ── Social Auth ──
        Row(
          children: [
            Expanded(child: _googleButton()),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: _secondaryButton(
                label: 'Mobile',
                icon: Icons.phone_android_rounded,
                onTap: () => setState(() {
                  _showPhoneInput = !_showPhoneInput;
                }),
              ),
            ),
          ],
        ),

        if (_showPhoneInput) ...[
          const SizedBox(height: AppSpacing.l),
          AnimatedSize(
            duration: AppMotion.standard,
            curve: AppMotion.easeInOut,
            child: _buildPhoneSection(),
          ),
        ],

        const SizedBox(height: AppSpacing.xxxl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
          child: Text(
            'By continuing, you agree to our Terms & Conditions and Privacy Policy.',
            textAlign: TextAlign.center,
            style: AppTypography.caption(false).copyWith(height: 1.6),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
      ],
    );
  }

  // ── Tab Switcher ──────────────────────────────────────────────────────────

  Widget _buildTabToggle() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: TabBar(
        controller: _tabController,
        onTap: (_) => setState(() {}),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.s),
          color: AppColors.surface,
          boxShadow: AppShadows.lightShadow,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textTertiary,
        labelStyle: AppTypography.headline(false).copyWith(fontSize: 14.5),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'Sign In'),
          Tab(text: 'Sign Up'),
        ],
      ),
    );
  }

  // ── Sign In Tab ───────────────────────────────────────────────────────────

  Widget _buildSignInTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputField(
            controller: _emailController,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            fieldKey: 'email',
            keyboardType: TextInputType.emailAddress),
        const SizedBox(height: AppSpacing.s),
        _passwordField(hint: 'Password'),
        const SizedBox(height: AppSpacing.xxs),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _showForgotPasswordDialog(),
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32)),
            child: Text('Forgot password?',
                style: AppTypography.footnote(false).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        _primaryButton(
            label: 'Sign In', onTap: _isLoading ? null : _emailSignIn),
        const SizedBox(height: AppSpacing.l),
        Center(
          child: GestureDetector(
            onTap: () {
              _tabController.animateTo(1);
              setState(() {});
            },
            child: RichText(
              text: TextSpan(
                style: AppTypography.subheadline(false).copyWith(fontSize: 14),
                children: [
                  const TextSpan(text: "Don't have an account? "),
                  TextSpan(
                    text: 'Sign Up',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Sign Up Tab ───────────────────────────────────────────────────────────

  Widget _buildSignUpTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputField(
            controller: _nameController,
            hint: 'Full name',
            icon: Icons.person_outline_rounded,
            fieldKey: 'name',
            keyboardType: TextInputType.name),
        const SizedBox(height: AppSpacing.s),
        _inputField(
            controller: _emailController,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            fieldKey: 'signup_email',
            keyboardType: TextInputType.emailAddress),
        const SizedBox(height: AppSpacing.s),
        _passwordField(hint: 'Password (min. 6 chars)'),
        const SizedBox(height: AppSpacing.xl),
        _primaryButton(
            label: 'Create Account',
            onTap: _isLoading ? null : _emailSignUp),
        const SizedBox(height: AppSpacing.l),
        Center(
          child: GestureDetector(
            onTap: () {
              _tabController.animateTo(0);
              setState(() {});
            },
            child: RichText(
              text: TextSpan(
                style: AppTypography.subheadline(false).copyWith(fontSize: 14),
                children: [
                  const TextSpan(text: 'Already have an account? '),
                  TextSpan(
                    text: 'Sign In',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Phone / OTP Section ───────────────────────────────────────────────────

  Widget _buildPhoneSection() {
    if (_otpSent) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.l),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.l),
          border: Border.all(color: AppColors.separator),
          boxShadow: AppShadows.lightShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: const Icon(Icons.sms_outlined,
                      color: AppColors.primary, size: 18),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text('OTP sent to $_formattedPhone',
                      style: AppTypography.footnote(false)
                          .copyWith(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            _otpField(),
            const SizedBox(height: AppSpacing.m),
            _primaryButton(
                label: 'Verify OTP', onTap: _isLoading ? null : _verifyOtp),
            const SizedBox(height: AppSpacing.xs),
            Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _otpSent = false;
                  _otpController.clear();
                }),
                child: Text('← Change number',
                    style: AppTypography.footnote(false)
                        .copyWith(color: AppColors.primary)),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.l),
        border: Border.all(color: AppColors.separator),
        boxShadow: AppShadows.lightShadow,
      ),
      child: Column(
        children: [
          _phoneField(),
          const SizedBox(height: AppSpacing.m),
          _primaryButton(
              label: 'Send OTP', onTap: _isLoading ? null : _sendOtp),
        ],
      ),
    );
  }

  // ── Shared Input Widgets ──────────────────────────────────────────────────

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
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(
          color: isFocused ? AppColors.primary : AppColors.separator,
          width: isFocused ? 1.5 : 1,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : AppShadows.lightShadow,
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: AppTypography.callout(false).copyWith(
            fontSize: 15, fontWeight: FontWeight.w500),
        onTap: () => setState(() => _focusedField = fieldKey),
        onEditingComplete: () => setState(() => _focusedField = null),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTypography.callout(false).copyWith(
              fontSize: 15, color: AppColors.textTertiary),
          prefixIcon: Icon(icon,
              color: isFocused ? AppColors.primary : AppColors.textTertiary,
              size: 21),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _passwordField({required String hint}) {
    final isFocused = _focusedField == 'password';
    return AnimatedContainer(
      duration: AppMotion.fast,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(
          color: isFocused ? AppColors.primary : AppColors.separator,
          width: isFocused ? 1.5 : 1,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : AppShadows.lightShadow,
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: !_showPassword,
        style: AppTypography.callout(false).copyWith(
            fontSize: 15, fontWeight: FontWeight.w500),
        onTap: () => setState(() => _focusedField = 'password'),
        onEditingComplete: () => setState(() => _focusedField = null),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTypography.callout(false).copyWith(
              fontSize: 15, color: AppColors.textTertiary),
          prefixIcon: Icon(Icons.lock_outline_rounded,
              color: isFocused ? AppColors.primary : AppColors.textTertiary,
              size: 21),
          suffixIcon: IconButton(
            icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textTertiary,
                size: 20),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _phoneField() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(color: AppColors.separator),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: Text('🇮🇳 +91',
                style: AppTypography.callout(false).copyWith(
                    fontWeight: FontWeight.w600)),
          ),
          Container(width: 1, height: 24, color: AppColors.separator),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.callout(false).copyWith(
                  fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                border: InputBorder.none,
                counterText: '',
                hintText: '10-digit mobile number',
                hintStyle: AppTypography.callout(false).copyWith(
                    fontSize: 15, color: AppColors.textTertiary),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpField() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: TextField(
        controller: _otpController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTypography.title2(false).copyWith(
            fontSize: 24, letterSpacing: 12),
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: '',
          hintText: '• • • • • •',
          hintStyle: AppTypography.title2(false).copyWith(
              fontSize: 18,
              letterSpacing: 8,
              color: AppColors.textTertiary),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        ),
        onChanged: (v) {
          if (v.length == 6 && !_isLoading) _verifyOtp();
        },
      ),
    );
  }

  // ── Buttons ───────────────────────────────────────────────────────────────

  Widget _primaryButton({required String label, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: onTap == null ? null : AppColors.heroGradient,
          color: onTap == null ? AppColors.surfaceElevated : null,
          borderRadius: BorderRadius.circular(AppRadius.m),
          boxShadow: onTap != null
              ? [
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6))
                ]
              : [],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation(Colors.white)))
              : Text(label,
                  style: AppTypography.headline(false).copyWith(
                      color: onTap == null
                          ? AppColors.textTertiary
                          : Colors.white,
                      fontSize: 16,
                      letterSpacing: 0.2)),
        ),
      ),
    );
  }

  Widget _googleButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _googleSignIn,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.m),
          border: Border.all(color: AppColors.separator, width: 1.5),
          boxShadow: AppShadows.lightShadow,
        ),
        child: _isLoading
            ? const Center(
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                            AppColors.primary))))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('G',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4285F4))),
                  const SizedBox(width: AppSpacing.xs),
                  Text('Google',
                      style: AppTypography.headline(false)
                          .copyWith(fontSize: 14)),
                ],
              ),
      ),
    );
  }

  Widget _secondaryButton(
      {required String label, IconData? icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.m),
          border: Border.all(color: AppColors.separator, width: 1.5),
          boxShadow: AppShadows.lightShadow,
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon ?? Icons.sms_outlined,
                  color: AppColors.textSecondary, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Text(label,
                  style: AppTypography.headline(false).copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider(String label) {
    return Row(children: [
      Expanded(child: Divider(color: AppColors.separator, thickness: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        child: Text(label,
            style: AppTypography.caption(false).copyWith(
                fontWeight: FontWeight.w700, letterSpacing: 0.8)),
      ),
      Expanded(child: Divider(color: AppColors.separator, thickness: 1)),
    ]);
  }

  // ── Business Partner Footer ───────────────────────────────────────────────

  Widget _buildBusinessPartnerFooter() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.separator)),
        boxShadow: AppShadows.lightShadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl, vertical: AppSpacing.s),
          child: GestureDetector(
            onTap: _navigateToPortal,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadius.s),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.storefront_rounded,
                      color: AppColors.textSecondary, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Seller & Partner Login',
                    style: AppTypography.headline(false).copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Icon(Icons.arrow_forward_ios_rounded,
                      color: AppColors.textTertiary, size: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Forgot Password Dialog ────────────────────────────────────────────────

  void _showForgotPasswordDialog() {
    final resetController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text('Reset Password',
            style: AppTypography.title3(false)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your email and we\'ll send a reset link.',
                style: AppTypography.subheadline(false)),
            const SizedBox(height: AppSpacing.l),
            TextField(
              controller: resetController,
              keyboardType: TextInputType.emailAddress,
              style: AppTypography.callout(false),
              decoration: InputDecoration(
                hintText: 'Email address',
                hintStyle: AppTypography.callout(false)
                    .copyWith(color: AppColors.textTertiary),
                filled: true,
                fillColor: AppColors.surfaceElevated,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.s),
                    borderSide: BorderSide(color: AppColors.separator)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.s),
                    borderSide: BorderSide(color: AppColors.separator)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.s),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 1.5)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: AppTypography.footnote(false)
                      .copyWith(color: AppColors.textSecondary))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Reset link sent to ${resetController.text}'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.sRadius),
                margin: const EdgeInsets.all(AppSpacing.m),
              ));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.s))),
            child: const Text('Send Link',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
