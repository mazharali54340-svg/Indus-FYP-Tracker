import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/milestone.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'supervisor_review_screen.dart';

// Supervisor: the milestones of one group (live from Firestore). Tap one to review it.
class GroupMilestonesScreen extends StatefulWidget {
  final GroupInfo group;
  const GroupMilestonesScreen({super.key, required this.group});

  @override
  State<GroupMilestonesScreen> createState() => _GroupMilestonesScreenState();
}

class _GroupMilestonesScreenState extends State<GroupMilestonesScreen> {
  late final Stream<List<Milestone>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = DbService.milestones(widget.group.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      body: StreamBuilder<List<Milestone>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(errorText(snap.error!), textAlign: TextAlign.center),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const Center(child: Text('This group has no milestones yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.m),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final m = items[i];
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
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SupervisorReviewScreen(
                        group: widget.group,
                        milestone: m,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
