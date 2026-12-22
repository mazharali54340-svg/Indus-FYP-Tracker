import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../models/group.dart';
import '../theme.dart';
import 'create_group_screen.dart';
import 'login_screen.dart';
import 'milestone_board_screen.dart';
import 'progress_report_screen.dart';

// Screen 3: Student home. Shows the group, or asks to create one (first time only).
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  GroupInfo? _group;

  Future<void> _createGroup() async {
    final g = await Navigator.push<GroupInfo>(
      context,
      MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
    );
    if (g != null && mounted) setState(() => _group = g);
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = _group;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My FYP Group'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: group == null ? _emptyState() : _groupView(group),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups, size: 72, color: AppColors.navy),
          const SizedBox(height: AppSpacing.m),
          const Text('No FYP group yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSpacing.s),
          const Text(
            'Create your group to start tracking milestones.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.l),
          ElevatedButton(
            onPressed: _createGroup,
            child: const Text('CREATE FYP GROUP'),
          ),
        ],
      ),
    );
  }

  Widget _groupView(GroupInfo g) {
    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.s),
                const Text('Members',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                ...g.memberEmails.map((e) => Text(e)),
                const SizedBox(height: AppSpacing.s),
                Text('Supervisor: ${g.supervisorEmail}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        ElevatedButton.icon(
          icon: const Icon(Icons.view_kanban),
          label: const Text('OPEN MILESTONE BOARD'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MilestoneBoardScreen()),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        OutlinedButton.icon(
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('PROGRESS REPORT'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProgressReportScreen(milestones: sampleMilestones),
            ),
          ),
        ),
      ],
    );
  }
}
