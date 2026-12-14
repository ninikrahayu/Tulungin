import 'package:flutter/material.dart';
import '../../models.dart';
import '../common/widgets.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.profile,
    required this.jobs,
    required this.applications,
    required this.onCreate,
    required this.onOpen,
    required this.onBrowse,
  });

  final UserProfile profile;
  final List<UserJob> jobs;
  final List<JobApplication> applications;
  final VoidCallback onCreate;
  final ValueChanged<UserJob> onOpen;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final active = jobs.where((job) {
      final mine =
          job.requesterId == profile.id ||
          job.helperId == profile.id ||
          applications.any(
            (app) =>
                app.jobId == job.id &&
                app.applicantId == profile.id &&
                app.status == 'accepted',
          );
      return mine &&
          job.status != JobStatus.completed &&
          job.status != JobStatus.cancelled;
    }).toList();
    final available = jobs
        .where(
          (job) =>
              job.status == JobStatus.available &&
              job.requesterId != profile.id,
        )
        .take(3)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 90),
      children: [
        Row(
          children: [
            Image.asset('assets/images/logo.png', width: 52, height: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Halo, ${profile.name.trim().isEmpty ? 'Pengguna' : profile.name.split(' ').first}!',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: appMint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Butuh bantuan?',
                style: TextStyle(
                  color: appInk,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Buat permintaan dan temukan Penulung untuk membantumu.',
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Buat Permintaan'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionTitle(title: 'Aktivitas Saya', onSeeAll: null),
        if (active.isEmpty)
          const EmptyState(
            title: 'Belum ada aktivitas',
            message: 'Job yang kamu buat atau ambil tampil di sini.',
          )
        else
          ...active
              .take(3)
              .map((job) => JobCard(job: job, onTap: () => onOpen(job))),
        const SizedBox(height: 18),
        SectionTitle(title: 'Job Tersedia', onSeeAll: onBrowse),
        if (available.isEmpty)
          const EmptyState(
            title: 'Belum ada job',
            message: 'Coba lagi nanti atau buat permintaan bantuanmu.',
          )
        else
          ...available.map(
            (job) => JobCard(job: job, onTap: () => onOpen(job)),
          ),
      ],
    );
  }
}
