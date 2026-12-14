import 'package:flutter/material.dart';
import '../../models.dart';
import '../common/widgets.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({
    super.key,
    required this.profile,
    required this.jobs,
    required this.applications,
    required this.onOpen,
  });

  final UserProfile profile;
  final List<UserJob> jobs;
  final List<JobApplication> applications;
  final ValueChanged<UserJob> onOpen;

  @override
  Widget build(BuildContext context) {
    final history = jobs.where((job) {
      final isParticipant =
          job.requesterId == profile.id ||
          job.helperId == profile.id ||
          applications.any(
            (app) =>
                app.jobId == job.id &&
                app.applicantId == profile.id &&
                app.status == 'accepted',
          );
      return isParticipant && job.status != JobStatus.available;
    }).toList()..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          'Riwayat & Job Berlangsung (${history.length})',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (history.isEmpty)
          const EmptyState(
            title: 'Belum ada riwayat',
            message:
                'Job yang diambil, selesai, atau dibatalkan tampil di sini.',
          )
        else
          ...history.map((job) => JobCard(job: job, onTap: () => onOpen(job))),
      ],
    );
  }
}
