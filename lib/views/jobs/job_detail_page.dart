import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../models.dart';
import '../../data.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../chat/chat_page.dart';
import '../common/widgets.dart';
import 'job_completion_page.dart';
import 'job_map.dart';

class JobDetailPage extends StatelessWidget {
  JobDetailPage({
    super.key,
    required this.profile,
    required this.job,
    required this.jobs,
    required this.applications,
  });
  final UserProfile profile;
  final UserJob job;
  final List<UserJob> jobs;
  final List<JobApplication> applications;

  final _jobViewModel = JobViewModel();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Job')),
    body: StreamBuilder<List<UserJob>>(
      stream: _jobViewModel.jobsStream,
      builder: (context, jobsSnapshot) {
        final current =
            jobsSnapshot.data?.where((item) => item.id == job.id).firstOrNull ??
            job;
        return StreamBuilder<List<JobApplication>>(
          stream: _jobViewModel.applicationsStream,
          builder: (context, applicationsSnapshot) {
            final currentApplications =
                applicationsSnapshot.data ?? applications;
            final myApplication = currentApplications
                .where(
                  (item) =>
                      item.jobId == job.id && item.applicantId == profile.id,
                )
                .firstOrNull;
            final jobApplications = currentApplications
                .where((item) => item.jobId == job.id)
                .toList();
            final isRequester = current.requesterId == profile.id;
            return ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(
                  current.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                StatusPill(status: current.status),
                const SizedBox(height: 14),
                InfoCard(label: 'Kategori', value: current.category),
                InfoCard(
                  label: 'Detail Kebutuhan',
                  value: current.description,
                ),
                InfoCard(label: 'Lokasi', value: current.location),
                if (current.locationLat != null && current.locationLng != null)
                  SizedBox(
                    height: 210,
                    child: JobMap(
                      point: LatLng(current.locationLat!, current.locationLng!),
                    ),
                  ),
                InfoCard(label: 'Waktu', value: current.scheduledAt),
                InfoCard(
                  label: 'Upah Jasa',
                  value: rupiahFormatter.format(current.fee),
                ),
                if (isRequester) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Daftar Pelamar (${jobApplications.length})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (jobApplications.isEmpty)
                    const EmptyState(
                      title: 'Belum ada pelamar',
                      message: 'Penulung yang melamar akan muncul di sini.',
                    )
                  else
                    ...jobApplications.map(
                      (app) => Card(
                        child: ListTile(
                          title: Text(app.applicantName),
                          subtitle: Text('Status: ${app.status}'),
                          trailing:
                              current.status == JobStatus.available &&
                                  app.status == 'pending'
                              ? FilledButton(
                                  onPressed: () => performAsyncAction(
                                    context,
                                    () => _jobViewModel.selectApplicant(
                                      current,
                                      app,
                                      profile,
                                    ),
                                    success: 'Penulung berhasil dipilih.',
                                  ),
                                  child: const Text('Terima'),
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                if (isRequester && current.helperId != null) ...[
                  OutlinedButton.icon(
                    onPressed: () => _openChat(context, current, profile),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Buka Chat'),
                  ),
                  FilledButton(
                    onPressed: () => _openCompletion(context, current, profile),
                    child: const Text('Bukti & Penyelesaian'),
                  ),
                ] else if (!isRequester &&
                    current.status == JobStatus.available &&
                    myApplication == null)
                  FilledButton(
                    onPressed: () => performAsyncAction(
                      context,
                      () => _jobViewModel.applyForJob(current, profile),
                      success: 'Lamaran berhasil dikirim.',
                    ),
                    child: const Text('Lamar Job'),
                  )
                else if (!isRequester && myApplication != null)
                  InfoCard(
                    label: 'Status Lamaran',
                    value: 'Lamaran ${myApplication.status}',
                  ),
                if (myApplication?.status == 'accepted' ||
                    current.helperId == profile.id) ...[
                  FilledButton(
                    onPressed: current.status == JobStatus.accepted
                        ? () => performAsyncAction(
                            context,
                            () => _jobViewModel.startJob(current, profile),
                            success: 'Status diperbarui: sedang dikerjakan.',
                          )
                        : null,
                    child: const Text('Mulai pekerjaan'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openChat(context, current, profile),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Buka Chat'),
                  ),
                  FilledButton(
                    onPressed: () => _openCompletion(context, current, profile),
                    child: const Text('Bukti & Penyelesaian'),
                  ),
                ],
                if (current.status == JobStatus.completed) ...[
                  const SizedBox(height: 10),
                  if (current.requesterId == profile.id && current.rating == 0)
                    FilledButton(
                      onPressed: () => _openReview(context, current, profile),
                      child: const Text('Beri Ulasan'),
                    ),
                  if (current.requesterId == profile.id && !current.paid)
                    OutlinedButton(
                      onPressed: () => _openPayment(context, current, profile),
                      child: const Text('Pembayaran'),
                    ),
                  if (current.rating > 0)
                    InfoCard(
                      label: 'Ulasan',
                      value:
                          '${'★' * current.rating}${'☆' * (5 - current.rating)} ${current.review}',
                    ),
                ],
              ],
            );
          },
        );
      },
    ),
  );

  Future<void> _openChat(
    BuildContext context,
    UserJob job,
    UserProfile profile,
  ) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ChatPage(
          profile: profile,
          conversationId: job.id,
          collection: 'jobs',
          title: job.title,
          job: job,
        ),
      ),
    );
  }

  Future<void> _openCompletion(
    BuildContext context,
    UserJob job,
    UserProfile profile,
  ) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => JobCompletionPage(job: job, profile: profile),
      ),
    );
  }

  Future<void> _openReview(
    BuildContext context,
    UserJob job,
    UserProfile profile,
  ) async {
    var rating = 0;
    final text = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Beri Ulasan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                children: List.generate(
                  5,
                  (index) => IconButton(
                    onPressed: () => setState(() => rating = index + 1),
                    icon: Icon(index < rating ? Icons.star : Icons.star_border),
                  ),
                ),
              ),
              TextField(
                controller: text,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Ulasan'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
    if (result == true && context.mounted) {
      await performAsyncAction(
        context,
        () => _jobViewModel.submitReview(job, profile, rating, text.text),
        success: 'Ulasan berhasil disimpan.',
      );
    }
    text.dispose();
  }

  Future<void> _openPayment(
    BuildContext context,
    UserJob job,
    UserProfile profile,
  ) async {
    var method = TulunginData.paymentMethods.first;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Pembayaran'),
          content: DropdownButtonFormField<String>(
            initialValue: method,
            decoration: const InputDecoration(labelText: 'Metode Pembayaran'),
            items: TulunginData.paymentMethods
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: (value) => setState(() => method = value ?? method),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Bayar'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && context.mounted) {
      await performAsyncAction(
        context,
        () => _jobViewModel.pay(job, profile, method),
        success: 'Pembayaran simulasi berhasil.',
      );
    }
  }
}
