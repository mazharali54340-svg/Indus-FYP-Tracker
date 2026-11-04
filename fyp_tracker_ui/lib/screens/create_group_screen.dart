import 'package:flutter/material.dart';
import '../models/group.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

// Screen 4: Create FYP Group (wireframe 2). Returns the new group to the previous screen.
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _m1Ctrl = TextEditingController();
  final _m2Ctrl = TextEditingController();
  final _m3Ctrl = TextEditingController();
  final _supCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _m1Ctrl.dispose();
    _m2Ctrl.dispose();
    _m3Ctrl.dispose();
    _supCtrl.dispose();
    super.dispose();
  }

  void _create() {
    if (!_formKey.currentState!.validate()) return;
    final members = [_m1Ctrl, _m2Ctrl, _m3Ctrl]
        .map((c) => c.text.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    Navigator.pop(
      context,
      GroupInfo(
        name: _nameCtrl.text.trim(),
        memberEmails: members,
        supervisorEmail: _supCtrl.text.trim(),
      ),
    );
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
                    onPressed: _create, child: const Text('CREATE GROUP')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
