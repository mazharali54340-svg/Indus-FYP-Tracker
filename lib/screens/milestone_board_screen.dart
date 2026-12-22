import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/milestone.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'milestone_details_screen.dart';
import 'progress_report_screen.dart';

// Milestone Board: reads the group's milestones from Firestore (live) in three tabs.
class MilestoneBoardScreen extends StatefulWidget {
  final GroupInfo group;
  const MilestoneBoardScreen({super.key, required this.group});

  @override
  State<MilestoneBoardScreen> createState() => _MilestoneBoardScreenState();
}

class _MilestoneBoardScreenState extends State<MilestoneBoardScreen> {
  late final Stream<List<Milestone>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = DbService.milestones(widget.group.id);
  }

  void _open([Milestone? milestone]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MilestoneDetailsScreen(
          group: widget.group,
          milestone: milestone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Milestone Board'),
          actions: [
            IconButton(
              icon: const Icon(Icons.assessment),
              tooltip: 'Progress report',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProgressReportScreen(group: widget.group),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'To Do'),
              Tab(text: 'In Progress'),
              Tab(text: 'Done'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          tooltip: 'Add milestone',
          onPressed: () => _open(),
          child: const Icon(Icons.add),
        ),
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
            final all = snap.data!;
            return TabBarView(
              children: [
                _list(all, MilestoneStatus.todo),
                _list(all, MilestoneStatus.inProgress),
                _list(all, MilestoneStatus.done),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(List<Milestone> all, MilestoneStatus status) {
    final items = all.where((m) => m.status == status).toList();
    if (items.isEmpty) {
      return const Center(child: Text('No milestones here yet'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(items[i]),
    );
  }

  Widget _card(Milestone m) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: InkWell(
        onTap: () => _open(m),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.s),
              Text('Due ${formatDate(m.dueDate)}'),
              const SizedBox(height: AppSpacing.s),
              Row(
                children: [
                  DuePill(status: m.dueStatus),
                  const SizedBox(width: AppSpacing.s),
                  ReviewPill(status: m.review),
                  if (m.proofLink != null) ...[
                    const SizedBox(width: AppSpacing.s),
                    const Icon(Icons.link, size: 18, color: AppColors.navy),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
