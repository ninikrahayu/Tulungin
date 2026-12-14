import 'package:flutter/material.dart';
import '../../data.dart';

const adminInk = Color(0xFF0F282F);
const adminMint = Color(0xFFD7F3F3);

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 52) / 2,
    child: Card(
      color: adminMint,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 23,
                color: adminInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AdminMenuTile extends StatelessWidget {
  const AdminMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: adminInk,
        child: Icon(Icons.people_outline, color: Colors.white),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class AdminLoading extends StatelessWidget {
  const AdminLoading({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class AdminEmpty extends StatelessWidget {
  const AdminEmpty({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Belum ada data.'));
}

class AdminError extends StatelessWidget {
  const AdminError({super.key, required this.error});
  final String error;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Text(
        'Tidak dapat memuat data: $error',
        textAlign: TextAlign.center,
      ),
    ),
  );
}

void adminPush(BuildContext context, Widget page) {
  Navigator.push<void>(context, MaterialPageRoute<void>(builder: (_) => page));
}

Future<void> editCategory(
  BuildContext context,
  String? id,
  String initial,
) async {
  final controller = TextEditingController(text: initial);
  final save = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(id == null ? 'Tambah Kategori' : 'Edit Kategori'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nama Kategori'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (save == true && context.mounted) {
    await adminAction(
      context,
      () => TulunginData.saveCategory(id, controller.text),
    );
  }
  controller.dispose();
}

Future<void> deleteCategory(
  BuildContext context,
  String id,
  String name,
) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hapus kategori?'),
      content: Text('Hapus "$name"?'),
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
    await adminAction(context, () => TulunginData.deleteCategory(id));
  }
}

Future<void> adminAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Perubahan disimpan.')));
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }
}

String formatFee(int value) => 'Rp${value.toString()}';
