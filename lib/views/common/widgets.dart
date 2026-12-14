import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models.dart';

const appMint = Color(0xFFD7F3F3);
const appInk = Color(0xFF0F282F);
const appMuted = Color(0xFF5F6368);

final rupiahFormatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
);

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job, required this.onTap});
  final UserJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              job.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              job.category,
              style: const TextStyle(color: appMuted, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 17, color: appMuted),
                Expanded(
                  child: Text(
                    job.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: appMuted),
                  ),
                ),
                Text(
                  rupiahFormatter.format(job.fee),
                  style: const TextStyle(
                    color: appInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            StatusPill(status: job.status),
          ],
        ),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      if (onSeeAll != null)
        TextButton(onPressed: onSeeAll, child: const Text('Lihat Semua')),
    ],
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});
  final JobStatus status;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: status == JobStatus.completed
            ? const Color(0xFFD5F5E3)
            : status == JobStatus.cancelled
            ? const Color(0xFFFFDAD6)
            : appMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Text(
          status.label,
          style: const TextStyle(
            color: appInk,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: appMuted, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    this.max,
    this.lines = 1,
    this.keyboard,
    this.validator,
  });
  final TextEditingController controller;
  final String label;
  final int? max;
  final int lines;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    maxLength: max,
    maxLines: lines,
    keyboardType: keyboard,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator:
        validator ??
        (value) => (value ?? '').trim().isEmpty ? '$label wajib diisi.' : null,
  );
}

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.url, this.size = 46});
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: appMint,
    backgroundImage: url.startsWith('http') ? NetworkImage(url) : null,
    child: url.startsWith('http')
        ? null
        : const Icon(Icons.person_outline, color: appInk),
  );
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon, color: appInk),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: appMint,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(message),
      ],
    ),
  );
}

class LoadingScaffold extends StatelessWidget {
  const LoadingScaffold({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class ErrorScaffold extends StatelessWidget {
  const ErrorScaffold({super.key, required this.error});
  final String error;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Text('Gagal memuat data: $error', textAlign: TextAlign.center),
      ),
    ),
  );
}

Future<void> performAsyncAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (success != null && context.mounted) showAppMessage(context, success);
  } catch (error) {
    if (context.mounted) showAppMessage(context, friendlyError(error));
  }
}

String friendlyError(Object error) {
  final message = error.toString().replaceFirst('Exception: ', '');
  if (message.contains('permission-denied')) {
    return 'Akses ditolak oleh aturan Firebase. Hubungi admin.';
  }
  if (message.contains('network-request-failed')) {
    return 'Periksa koneksi internet, lalu coba lagi.';
  }
  return message;
}

void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

extension IterableFirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
