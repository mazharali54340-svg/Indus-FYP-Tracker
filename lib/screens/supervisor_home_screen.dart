import 'package:flutter/material.dart';
import '../models/group.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../theme.dart';
import 'group_milestones_screen.dart';
import 'login_screen.dart';

// Supervisor home: the groups whose supervisor email is the logged-in user's email.
class SupervisorHomeScreen extends StatefulWidget {
  const SupervisorHomeScreen({super.key});

  @override
  State<SupervisorHomeScreen> createState() => _SupervisorHomeScreenState();
}

class _SupervisorHomeScreenState extends State<SupervisorHomeScreen> {
  late final Stream<List<GroupInfo>> _groups;

  @override
  void initState() {
    super.initState();
    _groups = DbService.supervisorGroups(AuthService.currentEmail);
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
        title: const Text('Assigned Groups'),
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
          if (groups.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.l),
                child: Text(
                  'No groups assigned to you yet. A group appears here when students add your email as supervisor.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.m),
            itemCount: groups.length,
            itemBuilder: (context, i) {
              final g = groups[i];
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
                      builder: (_) => GroupMilestonesScreen(group: g),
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
