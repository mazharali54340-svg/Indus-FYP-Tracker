import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../theme.dart';
import 'group_milestones_screen.dart';
import 'login_screen.dart';

// Screen 7: Supervisor home - list of assigned groups.
class SupervisorHomeScreen extends StatelessWidget {
  const SupervisorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: sampleSupervisorGroups.length,
        itemBuilder: (context, i) {
          final g = sampleSupervisorGroups[i];
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.m),
            child: ListTile(
              contentPadding: const EdgeInsets.all(AppSpacing.m),
              leading: const Icon(Icons.groups, color: AppColors.navy, size: 36),
              title: Text(g.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${g.memberEmails.length} members'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GroupMilestonesScreen(groupName: g.name),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
