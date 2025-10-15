import 'package:flutter/material.dart';
import 'package:hopeconnect/pages/onboarding_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';

class LoginWithOnboardingPage extends StatefulWidget {
  const LoginWithOnboardingPage({super.key});

  @override
  State<LoginWithOnboardingPage> createState() =>
      _LoginWithOnboardingPageState();
}

class _LoginWithOnboardingPageState extends State<LoginWithOnboardingPage> {
  bool _showOnboarding = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('onboarding_seen') ?? false;

    setState(() {
      _showOnboarding = !seen;
      _loading = false;
    });
  }

  void _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);

    setState(() {
      _showOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Show onboarding first if not seen
    if (_showOnboarding) {
      return OnboardingPage(onFinish: _finishOnboarding);
    }

    return const LoginPage();
  }
}
