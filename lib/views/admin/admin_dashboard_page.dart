import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'admin_categories_page.dart';
import 'admin_chat_inbox_page.dart';
import 'admin_jobs_page.dart';
import 'admin_users_page.dart';
import 'admin_widgets.dart';

class AdminDashboardPage extends StatelessWidget {
  AdminDashboardPage({super.key, required this.profile});
  final UserProfile profile;

  final _adminViewModel = AdminViewModel();
  final _authViewModel = AuthViewModel();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Dashboard Admin',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          tooltip: 'Keluar',
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Keluar dari akun?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Keluar'),
                  ),
                ],
              ),
            );
            if (confirmed == true) await _authViewModel.signOut();
          },
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: StreamBuilder<List<UserProfile>>(
      stream: _adminViewModel.usersStream,
      builder: (context, usersSnapshot) => StreamBuilder<List<UserJob>>(
        stream: _adminViewModel.jobsStream,
        builder: (context, jobsSnapshot) =>
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: _adminViewModel.categoriesStream,
              builder: (context, categoriesSnapshot) {
                final users = usersSnapshot.data ?? [];
                final jobs = jobsSnapshot.data ?? [];
                final categories = categoriesSnapshot.data ?? [];
                final activeCount = jobs
                    .where(
                      (job) =>
                          job.status == JobStatus.available ||
                          job.status == JobStatus.accepted ||
                          job.status == JobStatus.inProgress ||
                          job.status == JobStatus.awaitingConfirmation,
                    )
                    .length;
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Halo, ${profile.name}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        StatCard(label: 'Total User', value: users.length),
                        StatCard(label: 'Total Job', value: jobs.length),
                        StatCard(
                          label: 'Total Kategori',
                          value: categories.length,
                        ),
                        StatCard(label: 'Job Aktif', value: activeCount),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Menu Utama',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AdminMenuTile(
                      icon: Icons.people_outline,
                      title: 'Kelola User/Akun',
                      subtitle: '${users.length} pengguna',
                      onTap: () =>
                          adminPush(context, AdminUsersPage(admin: profile)),
                    ),
                    AdminMenuTile(
                      icon: Icons.category_outlined,
                      title: 'Kelola Kategori',
                      subtitle: '${categories.length} kategori',
                      onTap: () => adminPush(context, const AdminCategoriesPage()),
                    ),
                    AdminMenuTile(
                      icon: Icons.work_outline,
                      title: 'Kelola Job',
                      subtitle: '${jobs.length} job',
                      onTap: () => adminPush(context, const AdminJobsPage()),
                    ),
                    AdminMenuTile(
                      icon: Icons.chat_outlined,
                      title: 'Chat',
                      subtitle: 'Percakapan dengan pengguna',
                      onTap: () =>
                          adminPush(context, AdminChatInboxPage(admin: profile)),
                    ),
                  ],
                );
              },
            ),
      ),
    ),
  );
}
