import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'student_home_screen.dart';
import 'supervisor_home_screen.dart';

// Splash: waits 2 seconds, then opens Login, or the home screen if the user is still logged in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Widget screen = const LoginScreen();
    try {
      if (AuthService.currentUser != null) {
        final role = await AuthService.currentRole();
        if (role == 'Student') {
          screen = const StudentHomeScreen();
        } else if (role == 'Supervisor') {
          screen = const SupervisorHomeScreen();
        }
      }
    } catch (_) {
      // No internet or no role found: fall back to Login.
    }
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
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
