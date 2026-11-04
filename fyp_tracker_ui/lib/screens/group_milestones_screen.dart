import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'supervisor_review_screen.dart';

// Screen 8: Supervisor opens a group's milestone list, then taps one to review it.
class GroupMilestonesScreen extends StatefulWidget {
  final String groupName;
  const GroupMilestonesScreen({super.key, required this.groupName});

  @override
  State<GroupMilestonesScreen> createState() => _GroupMilestonesScreenState();
}

class _GroupMilestonesScreenState extends State<GroupMilestonesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.groupName)),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: sampleMilestones.length,
        itemBuilder: (context, i) {
          final m = sampleMilestones[i];
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.m),
            child: ListTile(
              contentPadding: const EdgeInsets.all(AppSpacing.m),
              title: Text(m.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: Row(
                  children: [
                    Text('Due ${formatDate(m.dueDate)}'),
                    const SizedBox(width: AppSpacing.s),
                    ReviewPill(status: m.review),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupervisorReviewScreen(
                      milestone: m,
                      groupName: widget.groupName,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
          );
        },
      ),
    );
  }
}
