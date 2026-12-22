import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/milestone.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

// Milestone Details: add (milestone == null), update or delete a milestone in Firestore.
class MilestoneDetailsScreen extends StatefulWidget {
  final GroupInfo group;
  final Milestone? milestone;
  const MilestoneDetailsScreen({super.key, required this.group, this.milestone});

  @override
  State<MilestoneDetailsScreen> createState() => _MilestoneDetailsScreenState();
}

class _MilestoneDetailsScreenState extends State<MilestoneDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _proofCtrl;
  DateTime? _due;
  MilestoneStatus _status = MilestoneStatus.todo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final m = widget.milestone;
    _titleCtrl = TextEditingController(text: m?.title ?? '');
    _proofCtrl = TextEditingController(text: m?.proofLink ?? '');
    _due = m?.dueDate;
    _status = m?.status ?? MilestoneStatus.todo;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _proofCtrl.dispose();
    super.dispose();
  }

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save({bool submitForReview = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final link = _proofCtrl.text.trim();
    if (submitForReview && link.isEmpty) {
      _say('Add a proof link before submitting for review');
      return;
    }
    final old = widget.milestone;
    final m = Milestone(
      id: old?.id ?? '',
      title: _titleCtrl.text.trim(),
      dueDate: _due!,
      status: _status,
      proofLink: link.isEmpty ? null : link,
      comment: old?.comment ?? '',
      review: submitForReview ? ReviewStatus.pending : (old?.review ?? ReviewStatus.pending),
    );
    setState(() => _saving = true);
    try {
      await DbService.saveMilestone(widget.group.id, m, submitForReview: submitForReview);
      if (!mounted) return;
      _say(submitForReview
          ? 'Submitted for supervisor review'
          : (old == null ? 'Milestone added' : 'Milestone updated'));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _say(errorText(e));
      setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete milestone?'),
        content: Text('"${widget.milestone!.title}" will be removed for the whole group.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _saving = true);
    try {
      await DbService.deleteMilestone(widget.group.id, widget.milestone!.id);
      if (!mounted) return;
      _say('Milestone deleted');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _say(errorText(e));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.milestone;
    final comment = (m == null || m.comment.isEmpty) ? 'Waiting for review...' : m.comment;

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
                  value: _status,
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
                const SizedBox(height: AppSpacing.m),
                AppTextField(
                  label: 'Proof link (Drive, GitHub, etc.)',
                  controller: _proofCtrl,
                  keyboardType: TextInputType.url,
                  validator: Validators.optionalUrl,
                ),
                const SizedBox(height: AppSpacing.s),
                Row(
                  children: [
                    const Text('Supervisor comment',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: AppSpacing.s),
                    if (m != null) ReviewPill(status: m.review),
                  ],
                ),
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
                  onPressed: _saving ? null : () => _save(submitForReview: true),
                  child: const Text('SUBMIT FOR REVIEW'),
                ),
                const SizedBox(height: AppSpacing.s),
                OutlinedButton(
                  onPressed: _saving ? null : _save,
                  child: const Text('SAVE MILESTONE'),
                ),
                if (m != null) ...[
                  const SizedBox(height: AppSpacing.s),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.reject),
                    onPressed: _saving ? null : _delete,
                    child: const Text('DELETE MILESTONE'),
                  ),
                ],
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
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            // A new milestone cannot be due in the past; an old one keeps its date.
            final first = widget.milestone == null ? today : DateTime(2024);
            final picked = await showDatePicker(
              context: context,
              initialDate: _due ?? today,
              firstDate: first,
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
