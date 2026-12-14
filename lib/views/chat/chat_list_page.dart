import 'package:flutter/material.dart';
import '../../models.dart';
import '../../data.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../common/widgets.dart';
import 'chat_page.dart';

class ChatListPage extends StatelessWidget {
  ChatListPage({super.key, required this.profile});
  final UserProfile profile;

  final _jobViewModel = JobViewModel();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chat')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          color: appMint,
          child: ListTile(
            leading: const Icon(Icons.support_agent),
            title: const Text('Pusat Bantuan / Admin'),
            subtitle: const Text('Hubungi admin jika ada kendala'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatPage(
                  profile: profile,
                  conversationId: TulunginData.adminConversationId,
                  collection: 'conversations',
                  title: 'Chat dengan Admin',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Chat Pekerjaan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        StreamBuilder<List<UserJob>>(
          stream: _jobViewModel.jobsStream,
          builder: (context, snapshot) {
            final jobs =
                snapshot.data
                    ?.where(
                      (job) =>
                          job.requesterId == profile.id ||
                          job.helperId == profile.id,
                    )
                    .toList() ??
                [];
            if (jobs.isEmpty) {
              return const EmptyState(
                title: 'Belum ada percakapan',
                message: 'Buka chat dari pekerjaan yang sedang berjalan.',
              );
            }
            return Column(
              children: jobs
                  .map(
                    (job) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.chat_bubble_outline),
                        title: Text(job.title),
                        subtitle: Text(job.helperName ?? job.requesterName),
                        onTap: () => _openChat(context, job, profile),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    ),
  );

  void _openChat(BuildContext context, UserJob job, UserProfile profile) {
    Navigator.push(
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
}
