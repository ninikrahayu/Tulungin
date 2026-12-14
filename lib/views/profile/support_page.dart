import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models.dart';
import '../../data.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../common/widgets.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _messageController = TextEditingController();
  bool _busy = false;
  final _jobViewModel = JobViewModel();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bantuan')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Customer Service',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text('Ada kendala? Ceritakan kepada tim Tulungin.'),
        const SizedBox(height: 16),
        TextField(
          controller: _messageController,
          maxLines: 5,
          maxLength: 2000,
          decoration: const InputDecoration(labelText: 'Pesan Bantuan'),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _busy ? null : _send,
          child: const Text('Kirim Pesan'),
        ),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: TulunginData.db
              .collection('support_tickets')
              .where('userId', isEqualTo: widget.profile.id)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Tidak dapat memuat tiket: ${snapshot.error}');
            }
            final tickets = snapshot.data?.docs ?? [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tickets.isNotEmpty)
                  const Text(
                    'Riwayat bantuan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ...tickets.reversed.map(
                  (ticket) => InfoCard(
                    label: ticket.id,
                    value: ticket.data()['message'] as String? ?? '',
                  ),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      final id = await _jobViewModel.sendSupportTicket(
        widget.profile.id,
        _messageController.text,
      );
      _messageController.clear();
      if (mounted) showAppMessage(context, 'Tiket $id tersimpan.');
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
