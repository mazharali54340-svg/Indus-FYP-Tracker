import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../models/milestone.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'milestone_details_screen.dart';
import 'progress_report_screen.dart';

// Screen 5: Milestone Board (wireframe 3) with To Do / In Progress / Done tabs.
class MilestoneBoardScreen extends StatefulWidget {
  const MilestoneBoardScreen({super.key});

  @override
  State<MilestoneBoardScreen> createState() => _MilestoneBoardScreenState();
}

class _MilestoneBoardScreenState extends State<MilestoneBoardScreen> {
  Future<void> _open([Milestone? milestone]) async {
    final result = await Navigator.push<Milestone>(
      context,
      MaterialPageRoute(
        builder: (_) => MilestoneDetailsScreen(milestone: milestone),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (!sampleMilestones.contains(result)) sampleMilestones.add(result);
    });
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
                  builder: (_) =>
                      ProgressReportScreen(milestones: sampleMilestones),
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
        body: TabBarView(
          children: [
            _list(MilestoneStatus.todo),
            _list(MilestoneStatus.inProgress),
            _list(MilestoneStatus.done),
          ],
        ),
      ),
    );
  }

  Widget _list(MilestoneStatus status) {
    final items = sampleMilestones.where((m) => m.status == status).toList();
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
                  if (m.proofName != null)
                    const Icon(Icons.attach_file, size: 18, color: AppColors.navy),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
