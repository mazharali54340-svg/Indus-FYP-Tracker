import 'package:flutter/material.dart';
import '../models/group.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import 'create_group_screen.dart';
import 'login_screen.dart';
import 'milestone_board_screen.dart';
import 'progress_report_screen.dart';

// Student home: shows the student's group from Firestore, or asks to create one.
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  late final Stream<List<GroupInfo>> _groups;

  @override
  void initState() {
    super.initState();
    _groups = DbService.studentGroups(AuthService.currentEmail);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
      body: StreamBuilder<List<GroupInfo>>(
        stream: _groups,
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
          final groups = snap.data!;
          if (groups.isEmpty) return _emptyState();
          return _groupsView(groups);
        },
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Center(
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
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
              ),
              child: const Text('CREATE FYP GROUP'),
            ),
          ],
        ),
      ),
    );
  }

  // Shows every group of the student (one block per group).
  Widget _groupsView(List<GroupInfo> groups) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        for (final g in groups) ..._groupBlock(g),
      ],
    );
  }

  List<Widget> _groupBlock(GroupInfo g) {
    return [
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
            MaterialPageRoute(builder: (_) => MilestoneBoardScreen(group: g)),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        OutlinedButton.icon(
          icon: const Icon(Icons.assessment),
          label: const Text('PROGRESS REPORT'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProgressReportScreen(group: g)),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
    ];
  }
}
