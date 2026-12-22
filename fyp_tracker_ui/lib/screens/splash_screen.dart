import 'package:flutter/material.dart';
import '../theme.dart';
import 'login_screen.dart';

// Screen 0: splash. Waits 2 seconds, then opens Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fact_check, size: 88, color: Colors.white),
            SizedBox(height: AppSpacing.m),
            Text(
              'Indus FYP Tracker',
              style: TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: AppSpacing.s),
            Text(
              'Milestones. Proof. Feedback.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(height: AppSpacing.l),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
