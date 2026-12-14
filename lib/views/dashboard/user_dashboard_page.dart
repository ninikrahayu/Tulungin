import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../chat/chat_list_page.dart';
import '../common/widgets.dart';
import '../jobs/create_job_page.dart';
import '../jobs/job_detail_page.dart';
import '../profile/edit_profile_page.dart';
import '../profile/support_page.dart';
import 'browse_tab.dart';
import 'history_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

class UserDashboardPage extends StatefulWidget {
  const UserDashboardPage({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  int _tab = 0;
  final _jobViewModel = JobViewModel();
  final _authViewModel = AuthViewModel();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<UserJob>>(
    stream: _jobViewModel.jobsStream,
    builder: (context, jobsSnapshot) {
      if (jobsSnapshot.hasError) {
        return ErrorScaffold(error: jobsSnapshot.error.toString());
      }
      if (!jobsSnapshot.hasData) return const LoadingScaffold();
      return StreamBuilder<List<JobApplication>>(
        stream: _jobViewModel.applicationsStream,
        builder: (context, applicationSnapshot) {
          if (applicationSnapshot.hasError) {
            return ErrorScaffold(error: applicationSnapshot.error.toString());
          }
          if (!applicationSnapshot.hasData) return const LoadingScaffold();
          final jobs = jobsSnapshot.data!;
          final applications = applicationSnapshot.data!;
          final views = [
            HomeTab(
              profile: widget.profile,
              jobs: jobs,
              applications: applications,
              onCreate: _createJob,
              onOpen: (job) => _openJob(job, jobs, applications),
              onBrowse: () => setState(() => _tab = 1),
            ),
            BrowseTab(
              profile: widget.profile,
              jobs: jobs,
              applications: applications,
              onOpen: (job) => _openJob(job, jobs, applications),
            ),
            HistoryTab(
              profile: widget.profile,
              jobs: jobs,
              applications: applications,
              onOpen: (job) => _openJob(job, jobs, applications),
            ),
            ProfileTab(
              profile: widget.profile,
              onLogout: _confirmLogout,
              onEdit: () => _editProfile(),
              onSupport: () => _openSupport(),
              onChats: () => _openChats(),
            ),
          ];
          return Scaffold(
            appBar: AppBar(
              title: Text(
                const ['Beranda', 'Job Available', 'Histori', 'Profil'][_tab],
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: [
                if (_tab == 3)
                  IconButton(
                    tooltip: 'Keluar',
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout),
                  ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: IndexedStack(index: _tab, children: views),
            ),
            floatingActionButton: _tab == 3
                ? null
                : FloatingActionButton(
                    onPressed: _createJob,
                    backgroundColor: appInk,
                    foregroundColor: Colors.white,
                    tooltip: 'Buat Permintaan',
                    child: const Icon(Icons.add),
                  ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (index) => setState(() => _tab = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  label: 'Job Avail',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'Histori',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profil',
                ),
              ],
            ),
          );
        },
      );
    },
  );

  Future<void> _openJob(
    UserJob job,
    List<UserJob> jobs,
    List<JobApplication> applications,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JobDetailPage(
          profile: widget.profile,
          job: job,
          jobs: jobs,
          applications: applications,
        ),
      ),
    );
  }

  Future<void> _createJob() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateJobPage(profile: widget.profile),
      ),
    );
  }

  Future<void> _editProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditProfilePage(profile: widget.profile),
      ),
    );
  }

  Future<void> _openSupport() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SupportPage(profile: widget.profile),
      ),
    );
  }

  Future<void> _openChats() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatListPage(profile: widget.profile),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Sesi Anda akan diakhiri.'),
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
  }
}
