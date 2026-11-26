import 'package:flutter/material.dart';

import 'home_screen.dart';

/// First screen of the app: only the logo, then the home screen after 2s.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _goToHome();
  }

  Future<void> _goToHome() async {
    // Wait a moment so the user can see the logo.
    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return; // The screen was closed before the timer finished.

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/logo/route_logo.png',
          width: 200,
        ),
      ),
    );
  }
}
