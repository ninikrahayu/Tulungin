import 'package:flutter/material.dart';
import '../../models.dart';
import '../../data.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../common/widgets.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    required this.profile,
    required this.conversationId,
    required this.collection,
    required this.title,
    this.job,
    this.admin = false,
    this.conversation,
  });

  final UserProfile profile;
  final String conversationId;
  final String collection;
  final String title;
  final UserJob? job;
  final bool admin;
  final Map<String, dynamic>? conversation;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  bool _busy = false;
  final _jobViewModel = JobViewModel();
  final _adminViewModel = AdminViewModel();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Column(
      children: [
        Expanded(
          child: StreamBuilder<List<ChatMessage>>(
            stream: TulunginData.messages(
              widget.collection,
              widget.conversationId,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text('Tidak dapat memuat chat: ${snapshot.error}'),
                );
              }
              final messages = snapshot.data ?? [];
              if (messages.isEmpty) {
                return const EmptyState(
                  title: 'Belum ada pesan',
                  message: 'Kirim pesan untuk memulai percakapan.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(18),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final outgoing = message.senderId == widget.profile.id;
                  return Align(
                    alignment: outgoing
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 310),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: outgoing ? appMint : const Color(0xFFF0F2F2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.admin)
                            Text(
                              message.senderName,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: appInk,
                              ),
                            ),
                          Text(message.text),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Pesan',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _busy ? null : _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    try {
      if (widget.job != null) {
        await _jobViewModel.sendJobMessage(widget.job!, widget.profile, text);
      } else {
        if (widget.admin) {
          _adminViewModel.openAdminConversation(
            widget.conversation ?? {'id': widget.conversationId},
          );
        }
        await _adminViewModel.sendAdminMessage(
          widget.profile,
          text,
          admin: widget.admin,
        );
      }
      _controller.clear();
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
