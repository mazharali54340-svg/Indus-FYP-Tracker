import 'package:flutter/material.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'register_screen.dart';
import 'student_home_screen.dart';
import 'supervisor_home_screen.dart';

// Screen 1: Login (wireframe 1). Role toggle decides which home screen opens.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _role = 'Student';

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    final Widget next = _role == 'Student'
        ? const StudentHomeScreen()
        : const SupervisorHomeScreen();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Indus FYP Tracker')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.m),
                Container(
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    border: Border.all(color: AppColors.navy),
                  ),
                  child: const Center(
                    child: Icon(Icons.fact_check, size: 56, color: AppColors.navy),
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Student', label: Text('Student')),
                    ButtonSegment(value: 'Supervisor', label: Text('Supervisor')),
                  ],
                  selected: {_role},
                  onSelectionChanged: (s) => setState(() => _role = s.first),
                ),
                const SizedBox(height: AppSpacing.l),
                AppTextField(
                  label: 'Email',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                AppTextField(
                  label: 'Password',
                  controller: _passCtrl,
                  obscure: true,
                  validator: Validators.password,
                ),
                ElevatedButton(onPressed: _login, child: const Text('LOGIN')),
                const SizedBox(height: AppSpacing.s),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  ),
                  child: const Text('New user? Register here'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
