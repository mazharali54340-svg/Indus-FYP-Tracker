import 'package:flutter/material.dart';
import '../models/milestone.dart';
import '../theme.dart';

// Screen 9: Supervisor Review (wireframe 5): proof preview, comment, approve / reject.
class SupervisorReviewScreen extends StatefulWidget {
  final Milestone milestone;
  final String groupName;
  const SupervisorReviewScreen({
    super.key,
    required this.milestone,
    required this.groupName,
  });

  @override
  State<SupervisorReviewScreen> createState() => _SupervisorReviewScreenState();
}

class _SupervisorReviewScreenState extends State<SupervisorReviewScreen> {
  late final TextEditingController _commentCtrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _commentCtrl = TextEditingController(text: widget.milestone.comment);
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _decide(bool approve) {
    final comment = _commentCtrl.text.trim();
    if (!approve && comment.isEmpty) {
      setState(() => _error = 'A comment is required when rejecting');
      return;
    }
    widget.milestone.comment = comment;
    widget.milestone.review =
        approve ? ReviewStatus.approved : ReviewStatus.rejected;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(approve ? 'Milestone approved' : 'Milestone rejected')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.milestone;
    final hasProof = m.proofName != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Supervisor Review')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Milestone: ${m.title}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.s),
              Text('Group: ${widget.groupName}'),
              const SizedBox(height: AppSpacing.m),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  border: Border.all(color: Colors.black38),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(hasProof ? Icons.description : Icons.block,
                          size: 48, color: AppColors.navy),
                      const SizedBox(height: AppSpacing.s),
                      Text(hasProof ? m.proofName! : 'No proof attached yet'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              TextField(
                controller: _commentCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Comment',
                  hintText: 'Write feedback...',
                  border: const OutlineInputBorder(),
                  errorText: _error,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.approve),
                      onPressed: hasProof ? () => _decide(true) : null,
                      child: const Text('APPROVE'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.reject),
                      onPressed: hasProof ? () => _decide(false) : null,
                      child: const Text('REJECT'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
