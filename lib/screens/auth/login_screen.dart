import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  
  // Role Selection
  String? _selectedRole; // 'admin', 'delivery', or 'customer'

  // Tab controller for Sign In / Sign Up
  late TabController _tabController;

  // Email/password fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _showPassword = false;

  // Phone OTP fields
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _showPhoneInput = false;
  String? _formattedPhone;

  bool _isLoading = false;

  // Animations
  late AnimationController _slideController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fadeAnim = CurvedAnimation(parent: _slideController, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _emailSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _showError('Please enter email and password');
      return;
    }
    setState(() => _isLoading = true);
    final error = await context.read<AuthProvider>().signIn(email, password);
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
    final error = await context.read<AuthProvider>().signUp(email, password, name, role: _selectedRole ?? 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) _showError(error);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    final error = await context.read<AuthProvider>().signInWithGoogle(role: _selectedRole ?? 'customer');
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
    final error = await context
        .read<AuthProvider>()
        .verifyOtp(_formattedPhone ?? '', _otpController.text.trim(), role: _selectedRole ?? 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) _showError(error);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(fontSize: 13))),
      ]),
      backgroundColor: const Color(0xFFE53E3E),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.2 : 24.0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0A1A), Color(0xFF1A0A2E), Color(0xFF0D1B3E)],
          ),
        ),
        child: Stack(
          children: [
            // Decorative orbs
            Positioned(top: -80, left: -80,
                child: _orb(280, AppColors.primary.withOpacity(0.12))),
            Positioned(top: size.height * 0.35, right: -80,
                child: _orb(220, const Color(0xFF7C3AED).withOpacity(0.10))),
            Positioned(bottom: -60, left: size.width * 0.15,
                child: _orb(300, AppColors.primary.withOpacity(0.06))),

            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _selectedRole == null 
                        ? _buildRoleSelection() 
                        : _buildLoginFlow(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Role Selection Screen ──────────────────────────────────────────────────

  Widget _buildRoleSelection() {
    return Column(
      key: const ValueKey('RoleSelection'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [AppColors.primary, Color(0xFF7C3AED)],
            ),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withOpacity(0.35),
                  blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: const Icon(Icons.shopping_bag_rounded, size: 28, color: Colors.white),
        ),
        const SizedBox(height: 24),
        const Text(
          'Welcome to\nShopVerse',
          style: TextStyle(
            fontSize: 36, fontWeight: FontWeight.w800,
            color: Colors.white, height: 1.1, letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select your portal to continue',
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.45)),
        ),
        const SizedBox(height: 48),

        // Role Buttons
        _roleButton(
          title: 'Admin Portal',
          subtitle: 'Manage inventory and users',
          icon: Icons.admin_panel_settings_rounded,
          gradient: const [Color(0xFFE53E3E), Color(0xFFC53030)],
          onTap: () => setState(() => _selectedRole = 'admin'),
        ),
        const SizedBox(height: 16),
        _roleButton(
          title: 'Delivery Portal',
          subtitle: 'Manage your active deliveries',
          icon: Icons.local_shipping_rounded,
          gradient: const [Color(0xFF38A169), Color(0xFF276749)],
          onTap: () => setState(() => _selectedRole = 'delivery'),
        ),
        const SizedBox(height: 16),
        _roleButton(
          title: 'Customer Portal',
          subtitle: 'Shop the latest products',
          icon: Icons.person_rounded,
          gradient: const [AppColors.primary, Color(0xFF7C3AED)],
          onTap: () => setState(() => _selectedRole = 'customer'),
        ),
      ],
    );
  }

  Widget _roleButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            const SizedBox(width: 20),
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: gradient),
                boxShadow: [
                  BoxShadow(
                    color: gradient.first.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.45),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white.withOpacity(0.3), size: 28),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }

  // ── Login Flow Screen ──────────────────────────────────────────────────────

  Widget _buildLoginFlow() {
    String roleName = '';
    Color roleColor = AppColors.primary;
    if (_selectedRole == 'admin') {
      roleName = 'Admin Portal';
      roleColor = const Color(0xFFE53E3E);
    } else if (_selectedRole == 'delivery') {
      roleName = 'Delivery Portal';
      roleColor = const Color(0xFF38A169);
    } else {
      roleName = 'Customer Portal';
    }

    return Column(
      key: const ValueKey('LoginFlow'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back Button
        GestureDetector(
          onTap: () => setState(() {
            _selectedRole = null;
            _otpSent = false;
            _showPhoneInput = false;
            _emailController.clear();
            _passwordController.clear();
            _phoneController.clear();
          }),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white.withOpacity(0.5), size: 16),
              const SizedBox(width: 8),
              Text('Change Portal', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Header
        Row(
          children: [
            Container(
              width: 12, height: 12,
              decoration: BoxDecoration(shape: BoxShape.circle, color: roleColor,
                boxShadow: [BoxShadow(color: roleColor.withOpacity(0.5), blurRadius: 10)]
              ),
            ),
            const SizedBox(width: 12),
            Text(
              roleName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Glass Card
        SlideTransition(
          position: _slideAnim,
          child: _buildCard(),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'By continuing you agree to our\nTerms of Service & Privacy Policy',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11, height: 1.6),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Column(
            children: [
              // Global Social Logins (Above tabs)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  children: [
                    _googleButton(),
                    const SizedBox(height: 12),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: _buildPhoneSection(),
                    ),
                  ],
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _divider('OR EMAIL'),
              ),
              const SizedBox(height: 12),

              _buildTabToggle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _tabController.index == 0
                      ? _buildSignInTab()
                      : _buildSignUpTab(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
        ),
        child: TabBar(
          controller: _tabController,
          onTap: (_) => setState(() {}),
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            gradient: const LinearGradient(
              colors: [AppColors.primary, Color(0xFF7C3AED)],
            ),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'Sign In'),
            Tab(text: 'Sign Up'),
          ],
        ),
      ),
    );
  }

  // ── Sign In tab ────────────────────────────────────────────────────────────

  Widget _buildSignInTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        _inputField(controller: _emailController, hint: 'Email address', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 12),
        _passwordField(hint: 'Password'),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _showForgotPasswordDialog(),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
            child: Text('Forgot password?', style: TextStyle(color: AppColors.primary.withOpacity(0.85), fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 16),
        _primaryButton(label: 'Sign In', onTap: _isLoading ? null : _emailSignIn),

        // Demo buttons for fast testing
        const SizedBox(height: 24),
        _divider('DEMO LOGIN (For Testing)'),
        const SizedBox(height: 16),
        _buildDemoButton(),
      ],
    );
  }

  // ── Sign Up tab ────────────────────────────────────────────────────────────

  Widget _buildSignUpTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        _inputField(controller: _nameController, hint: 'Full name', icon: Icons.person_outline_rounded, keyboardType: TextInputType.name),
        const SizedBox(height: 12),
        _inputField(controller: _emailController, hint: 'Email address', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 12),
        _passwordField(hint: 'Password (min. 6 characters)'),
        const SizedBox(height: 20),
        _primaryButton(label: 'Create Account', onTap: _isLoading ? null : _emailSignUp),
      ],
    );
  }

  // ── Phone OTP section ──────────────────────────────────────────────────────

  Widget _buildPhoneSection() {
    if (!_showPhoneInput) {
      return _secondaryButton(
        label: 'Continue with Mobile',
        icon: Icons.phone_android_rounded,
        onTap: () => setState(() => _showPhoneInput = true),
      );
    }

    if (_otpSent) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('OTP sent to $_formattedPhone', style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12)),
          const SizedBox(height: 10),
          _otpField(),
          const SizedBox(height: 14),
          _primaryButton(label: 'Verify OTP', onTap: _isLoading ? null : _verifyOtp),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => setState(() { _otpSent = false; _otpController.clear(); }),
              child: Text('← Change number', style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 12)),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _phoneField(),
        const SizedBox(height: 14),
        _secondaryButton(label: 'Send OTP via SMS', onTap: _isLoading ? null : _sendOtp),
      ],
    );
  }

  Widget _buildDemoButton() {
    return _secondaryButton(
      label: 'Login as Demo ${_selectedRole == "admin" ? "Admin" : (_selectedRole == "delivery" ? "Delivery" : "Customer")}',
      onTap: () {
        if (_selectedRole == 'admin') {
          _emailController.text = 'admin@demo.com';
        } else if (_selectedRole == 'delivery') {
          _emailController.text = 'delivery@demo.com';
        } else {
          _emailController.text = 'demo@demo.com';
        }
        _passwordController.text = '123456';
        _emailSignIn();
      }
    );
  }

  // ── Reusable widgets ───────────────────────────────────────────────────────

  Widget _googleButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _googleSignIn,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: _isLoading
            ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white))))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 22, height: 22,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Center(
                      child: Text('G', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('Continue with Google', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }

  Widget _inputField({required TextEditingController controller, required String hint, required IconData icon, TextInputType keyboardType = TextInputType.text}) {
    return Container(
      height: 52,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.14))),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          border: InputBorder.none, hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.35), size: 20),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _passwordField({required String hint}) {
    return Container(
      height: 52,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.14))),
      child: TextField(
        controller: _passwordController,
        obscureText: !_showPassword,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          border: InputBorder.none, hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 14),
          prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.white.withOpacity(0.35), size: 20),
          suffixIcon: IconButton(
            icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white.withOpacity(0.4), size: 18),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _phoneField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.14))),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('🇮🇳 +91', style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          Container(width: 1, height: 26, color: Colors.white.withOpacity(0.15)),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone, maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                border: InputBorder.none, counterText: '', hintText: '10-digit mobile number',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 14),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpField() {
    return Container(
      height: 54,
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 1.5)),
      child: TextField(
        controller: _otpController, keyboardType: TextInputType.number, maxLength: 6, textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 10),
        decoration: InputDecoration(
          border: InputBorder.none, counterText: '', hintText: '• • • • • •',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 18, letterSpacing: 8),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onChanged: (v) { if (v.length == 6 && !_isLoading) _verifyOtp(); },
      ),
    );
  }

  Widget _primaryButton({required String label, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, height: 52,
        decoration: BoxDecoration(
          gradient: onTap != null ? const LinearGradient(colors: [AppColors.primary, Color(0xFF7C3AED)]) : null,
          color: onTap == null ? Colors.white12 : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: onTap != null ? [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 8))] : [],
        ),
        child: Center(
          child: _isLoading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
              : Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _secondaryButton({required String label, IconData? icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, height: 50,
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.18))),
        child: Center(
          child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon ?? Icons.sms_outlined, color: Colors.white70, size: 16),
                    const SizedBox(width: 8),
                    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _divider(String label) {
    return Row(children: [
      Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(label, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
      ),
      Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
    ]);
  }

  Widget _orb(double size, Color color) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
  }

  void _showForgotPasswordDialog() {
    final resetController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Password', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your email and we\'ll send a reset link.', style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: resetController, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Email address', hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                filled: true, fillColor: Colors.white.withOpacity(0.07),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.45)))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Reset link sent to ${resetController.text}'), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), margin: const EdgeInsets.all(16),
              ));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Send Link', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
