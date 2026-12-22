import 'package:flutter/material.dart';
import '../models/milestone.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

// Screen 6: Milestone Details + Proof (wireframe 4). Used for both "add" and "edit".
class MilestoneDetailsScreen extends StatefulWidget {
  final Milestone? milestone; // null = creating a new milestone
  const MilestoneDetailsScreen({super.key, this.milestone});

  @override
  State<MilestoneDetailsScreen> createState() => _MilestoneDetailsScreenState();
}

class _MilestoneDetailsScreenState extends State<MilestoneDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  DateTime? _due;
  MilestoneStatus _status = MilestoneStatus.todo;
  String? _proofName;

  @override
  void initState() {
    super.initState();
    final m = widget.milestone;
    _titleCtrl = TextEditingController(text: m?.title ?? '');
    _due = m?.dueDate;
    _status = m?.status ?? MilestoneStatus.todo;
    _proofName = m?.proofName;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _save({bool submitForReview = false}) {
    if (!_formKey.currentState!.validate()) return;
    if (submitForReview && _proofName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Attach a proof file before submitting for review')),
      );
      return;
    }
    final m = widget.milestone ??
        Milestone(title: _titleCtrl.text.trim(), dueDate: _due!);
    m.title = _titleCtrl.text.trim();
    m.dueDate = _due!;
    m.status = _status;
    m.proofName = _proofName;
    if (submitForReview) {
      m.review = ReviewStatus.pending;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Submitted for supervisor review')),
      );
    }
    Navigator.pop(context, m);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.milestone;
    final comment = (m == null || m.comment.isEmpty)
        ? 'Waiting for review...'
        : m.comment;

    return Scaffold(
      appBar: AppBar(
        title: Text(m == null ? 'New Milestone' : 'Milestone Details'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Title',
                  controller: _titleCtrl,
                  validator: (v) => Validators.required(v, 'Title'),
                ),
                _dateField(),
                const SizedBox(height: AppSpacing.m),
                DropdownButtonFormField<MilestoneStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: MilestoneStatus.values
                      .map((s) => DropdownMenuItem(
                          value: s, child: Text(statusLabel(s))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
                const SizedBox(height: AppSpacing.l),
                const Text('Proof of work',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.s),
                OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Attach PDF / Image'),
                  onPressed: () => setState(() => _proofName = 'screens_v1.pdf'),
                ),
                if (_proofName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s),
                    child: Row(
                      children: [
                        Expanded(child: Text('$_proofName (attached)')),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Remove file',
                          onPressed: () => setState(() => _proofName = null),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.m),
                const Text('Supervisor comment',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.s),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    border: Border.all(color: Colors.black26),
                  ),
                  child: Text(comment),
                ),
                const SizedBox(height: AppSpacing.l),
                ElevatedButton(
                  onPressed: () => _save(submitForReview: true),
                  child: const Text('SUBMIT FOR REVIEW'),
                ),
                const SizedBox(height: AppSpacing.s),
                OutlinedButton(
                  onPressed: _save,
                  child: const Text('SAVE MILESTONE'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateField() {
    return FormField<DateTime>(
      initialValue: _due,
      validator: (v) => v == null ? 'Please select a due date' : null,
      builder: (state) {
        return InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _due ?? DateTime.now(),
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              setState(() => _due = picked);
              state.didChange(picked);
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Due date',
              border: const OutlineInputBorder(),
              errorText: state.errorText,
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(_due == null ? 'Select date' : formatDate(_due!)),
          ),
        );
      },
    );
  }
}
