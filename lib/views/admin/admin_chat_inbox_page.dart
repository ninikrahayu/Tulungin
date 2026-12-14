import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models.dart';
import '../../data.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../chat/chat_page.dart';
import 'admin_widgets.dart';

class AdminChatInboxPage extends StatelessWidget {
  AdminChatInboxPage({super.key, required this.admin});
  final UserProfile admin;

  final _adminViewModel = AdminViewModel();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chat Pengguna')),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: TulunginData.db
          .collection('conversations')
          .orderBy('updatedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AdminError(error: snapshot.error.toString());
        }
        if (!snapshot.hasData) return const AdminLoading();
        final conversations = snapshot.data!.docs;
        if (conversations.isEmpty) return const AdminEmpty();
        return ListView(
          padding: const EdgeInsets.all(14),
          children: conversations.map((document) {
            final data = {'id': document.id, ...document.data()};
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: adminMint,
                  child: Icon(Icons.person_outline, color: adminInk),
                ),
                title: Text(data['userName'] as String? ?? 'Pengguna'),
                subtitle: Text(
                  data['lastMessage'] as String? ?? 'Belum ada pesan',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _adminViewModel.openAdminConversation(data);
                  Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatPage(
                        profile: admin,
                        conversationId: document.id,
                        collection: 'conversations',
                        title: data['userName'] as String? ?? 'Chat',
                        admin: true,
                        conversation: data,
                      ),
                    ),
                  );
                },
              ),
            );
          }).toList(),
        );
      },
    ),
  );
}
