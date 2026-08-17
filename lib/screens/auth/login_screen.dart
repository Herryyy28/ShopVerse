import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/screens/auth/portal_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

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
      if (error != null) {
        _showError(error);
      }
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
      if (error != null) {
        _showError(error);
      }
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    final error = await context
        .read<AuthProvider>()
        .signInWithGoogle(role: 'customer');
    if (mounted) {
      setState(() => _isLoading = false);
      if (error != null) {
        _showError(error);
      }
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
      if (error != null) {
        _showError(error);
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.warning_amber_rounded,
            color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(fontSize: 13))),
      ]),
      backgroundColor: const Color(0xFFE53E3E),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  void _navigateToPortal() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => const PortalLoginScreen(initialPage: 0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hPad = size.width > 600 ? size.width * 0.25 : 24.0;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 32),
                child: _buildLoginFlow(),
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
        // ShopVerse Logo / Branding
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.shopping_bag_rounded,
              color: AppColors.primary, size: 32),
        ),
        const SizedBox(height: 12),
        const Text(
          'ShopVerse',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 32),

        // Welcome Header
        const Text(
          'Welcome Back!',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Sign in to continue shopping',
          style: TextStyle(
            fontSize: 15,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 32),

        // Form Area
        _buildTabToggle(),
        const SizedBox(height: 16),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: _tabController.index == 0
              ? _buildSignInTab()
              : _buildSignUpTab(),
        ),

        const SizedBox(height: 32),
        _divider('OR CONTINUE WITH'),
        const SizedBox(height: 24),
        
        // Secondary Auth Options
        Row(
          children: [
            Expanded(child: _googleButton()),
            const SizedBox(width: 12),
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
          const SizedBox(height: 16),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _buildPhoneSection(),
          ),
        ],

        const SizedBox(height: 40),
        const Text(
          'By continuing, you agree to our Terms & Conditions and Privacy Policy.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black38, fontSize: 11, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildTabToggle() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TabBar(
        controller: _tabController,
        onTap: (_) => setState(() {}),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: Colors.black87,
        unselectedLabelColor: Colors.black45,
        labelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'Sign In'),
          Tab(text: 'Sign Up'),
        ],
      ),
    );
  }

  Widget _buildSignInTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputField(
            controller: _emailController,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _passwordField(hint: 'Password'),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _showForgotPasswordDialog(),
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
            child: const Text('Forgot password?',
                style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 16),
        _primaryButton(
            label: 'Sign In', onTap: _isLoading ? null : _emailSignIn),
        const SizedBox(height: 16),
        Center(
          child: GestureDetector(
            onTap: () {
              _tabController.animateTo(1);
              setState(() {});
            },
            child: const Text(
              "Don't have an account? Sign Up",
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputField(
            controller: _nameController,
            hint: 'Full name',
            icon: Icons.person_outline_rounded,
            keyboardType: TextInputType.name),
        const SizedBox(height: 16),
        _inputField(
            controller: _emailController,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _passwordField(hint: 'Password (min. 6 chars)'),
        const SizedBox(height: 24),
        _primaryButton(
            label: 'Create Account',
            onTap: _isLoading ? null : _emailSignUp),
      ],
    );
  }

  Widget _buildPhoneSection() {
    if (_otpSent) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('OTP sent to $_formattedPhone',
                style: const TextStyle(color: Colors.black54, fontSize: 13)),
            const SizedBox(height: 12),
            _otpField(),
            const SizedBox(height: 16),
            _primaryButton(
                label: 'Verify OTP', onTap: _isLoading ? null : _verifyOtp),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _otpSent = false;
                  _otpController.clear();
                }),
                child: const Text('← Change number',
                    style: TextStyle(color: AppColors.primary, fontSize: 13)),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _phoneField(),
          const SizedBox(height: 16),
          _primaryButton(
              label: 'Send OTP', onTap: _isLoading ? null : _sendOtp),
        ],
      ),
    );
  }

  Widget _googleButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _googleSignIn,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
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
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: const Center(
                      child: Text('G',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF4285F4))),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Google',
                      style: TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }

  Widget _inputField(
      {required TextEditingController controller,
      required String hint,
      required IconData icon,
      TextInputType keyboardType = TextInputType.text}) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.black87, fontSize: 15),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black38, fontSize: 15),
          prefixIcon: Icon(icon, color: Colors.black45, size: 22),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _passwordField({required String hint}) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: !_showPassword,
        style: const TextStyle(color: Colors.black87, fontSize: 15),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black38, fontSize: 15),
          prefixIcon:
              const Icon(Icons.lock_outline_rounded, color: Colors.black45, size: 22),
          suffixIcon: IconButton(
            icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.black45,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('🇮🇳 +91',
                style: TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ),
          Container(width: 1, height: 24, color: Colors.grey.shade300),
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: Colors.black87, fontSize: 15),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
                hintText: '10-digit mobile number',
                hintStyle: TextStyle(color: Colors.black38, fontSize: 15),
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: TextField(
        controller: _otpController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
            color: Colors.black87,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 10),
        decoration: const InputDecoration(
          border: InputBorder.none,
          counterText: '',
          hintText: '• • • • • •',
          hintStyle: TextStyle(
              color: Colors.black26, fontSize: 18, letterSpacing: 8),
          contentPadding: EdgeInsets.symmetric(horizontal: 16),
        ),
        onChanged: (v) {
          if (v.length == 6 && !_isLoading) _verifyOtp();
        },
      ),
    );
  }

  Widget _primaryButton({required String label, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: onTap == null ? Colors.grey.shade300 : AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: onTap != null
              ? [
                  BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 12,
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
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white)))
              : Text(label,
                  style: TextStyle(
                      color: onTap == null ? Colors.black38 : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _secondaryButton(
      {required String label, IconData? icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon ?? Icons.sms_outlined, color: Colors.black54, size: 20),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider(String label) {
    return Row(children: [
      Expanded(child: Divider(color: Colors.grey.shade200)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(label,
            style: const TextStyle(
                color: Colors.black38,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8)),
      ),
      Expanded(child: Divider(color: Colors.grey.shade200)),
    ]);
  }

  Widget _buildBusinessPartnerFooter() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: GestureDetector(
            onTap: _navigateToPortal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.business_center_rounded,
                    color: Colors.black54, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Business Partner Login',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final resetController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Password',
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your email and we\'ll send a reset link.',
                style: TextStyle(color: Colors.black54, fontSize: 14)),
            const SizedBox(height: 20),
            TextField(
              controller: resetController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Email address',
                hintStyle: const TextStyle(color: Colors.black38),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.black54))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Reset link sent to ${resetController.text}'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Send Link',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
