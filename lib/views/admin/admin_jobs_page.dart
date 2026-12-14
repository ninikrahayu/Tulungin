import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/admin_viewmodel.dart';
import 'admin_widgets.dart';

class AdminJobsPage extends StatefulWidget {
  const AdminJobsPage({super.key});
  @override
  State<AdminJobsPage> createState() => _AdminJobsPageState();
}

class _AdminJobsPageState extends State<AdminJobsPage> {
  final _query = TextEditingController();
  final _adminViewModel = AdminViewModel();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kelola Job')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _query,
            decoration: const InputDecoration(
              hintText: 'Cari job...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<UserJob>>(
            stream: _adminViewModel.jobsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AdminError(error: snapshot.error.toString());
              }
              if (!snapshot.hasData) return const AdminLoading();
              final query = _query.text.toLowerCase();
              final jobs = snapshot.data!
                  .where(
                    (job) =>
                        '${job.title} ${job.category} ${job.requesterName} ${job.status.label}'
                            .toLowerCase()
                            .contains(query),
                  )
                  .toList();
              if (jobs.isEmpty) return const AdminEmpty();
              return ListView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                children: jobs
                    .map(
                      (job) => Card(
                        child: ListTile(
                          title: Text(job.title),
                          subtitle: Text(
                            '${job.category} · ${job.requesterName}\n${job.status.label} · ${formatFee(job.fee)}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            tooltip: 'Hapus Job',
                            onPressed: () => _deleteJob(context, job),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ),
      ],
    ),
  );

  Future<void> _deleteJob(BuildContext context, UserJob job) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus job?'),
        content: Text('Hapus "${job.title}" dari Firestore?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await adminAction(context, () => _adminViewModel.deleteJob(job.id));
    }
  }
}
