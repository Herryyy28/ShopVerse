import 'package:flutter/material.dart';
import 'package:shopverse/screens/auth/login_screen.dart';

/// Legacy wrapper: Sign up is now integrated directly into [LoginScreen]
/// with unified Email/Password, Mobile OTP, and Google Authentication tabs.
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginScreen();
  }
}
