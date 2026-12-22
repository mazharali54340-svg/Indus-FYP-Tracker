import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/group.dart';
import '../models/milestone.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';

// Supervisor Review: shows the proof link, takes a comment, approves or rejects (saved in Firestore).
class SupervisorReviewScreen extends StatefulWidget {
  final GroupInfo group;
  final Milestone milestone;
  const SupervisorReviewScreen({
    super.key,
    required this.group,
    required this.milestone,
  });

  @override
  State<SupervisorReviewScreen> createState() => _SupervisorReviewScreenState();
}

class _SupervisorReviewScreenState extends State<SupervisorReviewScreen> {
  late final TextEditingController _commentCtrl;
  String? _error;
  bool _saving = false;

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

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _decide(bool approve) async {
    final comment = _commentCtrl.text.trim();
    if (!approve && comment.isEmpty) {
      setState(() => _error = 'A comment is required when rejecting');
      return;
    }
    setState(() => _saving = true);
    try {
      await DbService.review(
        widget.group.id,
        widget.milestone.id,
        approve ? ReviewStatus.approved : ReviewStatus.rejected,
        comment,
      );
      if (!mounted) return;
      _say(approve ? 'Milestone approved' : 'Milestone rejected');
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
    final proof = m.proofLink ?? '';
    final hasProof = proof.isNotEmpty;
    final canDecide = hasProof && !_saving;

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
              Text('Group: ${widget.group.name}'),
              const SizedBox(height: AppSpacing.m),
              Container(
                constraints: const BoxConstraints(minHeight: 180),
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  border: Border.all(color: Colors.black38),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(hasProof ? Icons.link : Icons.block,
                          size: 48, color: AppColors.navy),
                      const SizedBox(height: AppSpacing.s),
                      if (hasProof)
                        SelectableText(proof, textAlign: TextAlign.center)
                      else
                        const Text('No proof attached yet'),
                      if (hasProof)
                        TextButton.icon(
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('COPY LINK'),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: proof));
                            if (!mounted) return;
                            _say('Link copied');
                          },
                        ),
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
                      onPressed: canDecide ? () => _decide(true) : null,
                      child: const Text('APPROVE'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.reject),
                      onPressed: canDecide ? () => _decide(false) : null,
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
