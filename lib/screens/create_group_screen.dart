import 'package:flutter/material.dart';
import '../models/group.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

// Create FYP Group: saves the group in Firestore. The student's own email is always a member.
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  late final TextEditingController _m1Ctrl;
  final _m2Ctrl = TextEditingController();
  final _m3Ctrl = TextEditingController();
  final _supCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _m1Ctrl = TextEditingController(text: AuthService.currentEmail);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _m1Ctrl.dispose();
    _m2Ctrl.dispose();
    _m3Ctrl.dispose();
    _supCtrl.dispose();
    super.dispose();
  }

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;

    final typed = [_m1Ctrl, _m2Ctrl, _m3Ctrl]
        .map((c) => c.text.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
    if (typed.toSet().length != typed.length) {
      _say('Member emails must be different from each other');
      return;
    }
    final supervisor = _supCtrl.text.trim().toLowerCase();
    if (typed.contains(supervisor) || supervisor == AuthService.currentEmail) {
      _say('Supervisor email cannot be the same as a member email');
      return;
    }
    final members = <String>{AuthService.currentEmail, ...typed}
      ..remove('');

    setState(() => _saving = true);
    try {
      await DbService.createGroup(GroupInfo(
        name: _nameCtrl.text.trim(),
        memberEmails: members.toList(),
        supervisorEmail: supervisor,
      ));
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _say(errorText(e));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create FYP Group')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Project name',
                  controller: _nameCtrl,
                  validator: (v) => Validators.required(v, 'Project name'),
                ),
                AppTextField(
                  label: 'Member 1 email',
                  controller: _m1Ctrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                AppTextField(
                  label: 'Member 2 email (optional)',
                  controller: _m2Ctrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.optionalEmail,
                ),
                AppTextField(
                  label: 'Member 3 email (optional)',
                  controller: _m3Ctrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.optionalEmail,
                ),
                AppTextField(
                  label: 'Supervisor email',
                  controller: _supCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                ElevatedButton(
                  onPressed: _saving ? null : _create,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('CREATE GROUP'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
