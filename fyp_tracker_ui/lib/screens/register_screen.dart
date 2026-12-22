import 'package:flutter/material.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

// Screen 2: Register (the "Login / Register" step of the flow diagram).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _role = 'Student';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account created. Please log in.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  label: 'Full name',
                  controller: _nameCtrl,
                  validator: (v) => Validators.required(v, 'Full name'),
                ),
                AppTextField(
                  label: 'Email',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                AppTextField(
                  label: 'Password (min 6 characters)',
                  controller: _passCtrl,
                  obscure: true,
                  validator: Validators.password,
                ),
                AppTextField(
                  label: 'Confirm password',
                  controller: _confirmCtrl,
                  obscure: true,
                  validator: (v) => Validators.confirmPassword(v, _passCtrl.text),
                ),
                ElevatedButton(
                    onPressed: _register, child: const Text('REGISTER')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
