import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/admin_viewmodel.dart';
import 'admin_widgets.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key, required this.admin});
  final UserProfile admin;

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final _query = TextEditingController();
  final _adminViewModel = AdminViewModel();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kelola User/Akun')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
          child: TextField(
            controller: _query,
            decoration: const InputDecoration(
              hintText: 'Cari pengguna...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<UserProfile>>(
            stream: _adminViewModel.usersStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AdminError(error: snapshot.error.toString());
              }
              if (!snapshot.hasData) return const AdminLoading();
              final query = _query.text.toLowerCase();
              final users = snapshot.data!
                  .where(
                    (user) =>
                        user.name.toLowerCase().contains(query) ||
                        user.email.toLowerCase().contains(query) ||
                        user.phone.contains(query),
                  )
                  .toList();
              if (users.isEmpty) return const AdminEmpty();
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: adminMint,
                        child: Text(
                          user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                        ),
                      ),
                      title: Text(user.name.isEmpty ? 'Tanpa Nama' : user.name),
                      subtitle: Text(
                        '${user.email}\n${user.verified ? 'Terverifikasi' : 'Belum diverifikasi'} · ${user.active ? 'Aktif' : 'Nonaktif'}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showUser(context, user),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );

  Future<void> _showUser(BuildContext context, UserProfile user) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(user.email),
              Text(user.phone),
              Text(user.address),
              const SizedBox(height: 14),
              FilledButton.tonal(
                onPressed: user.id == widget.admin.id
                    ? null
                    : () async {
                        await adminAction(
                          context,
                          () => _adminViewModel.setUserActive(user, !user.active),
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                child: Text(user.active ? 'Nonaktifkan Akun' : 'Aktifkan Akun'),
              ),
              TextButton(
                onPressed: user.id == widget.admin.id
                    ? null
                    : () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Hapus profil pengguna?'),
                            content: const Text(
                              'Aksi ini hanya menghapus dokumen profil Firestore.',
                            ),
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
                          await adminAction(
                            context,
                            () => _adminViewModel.deleteUserProfile(user),
                          );
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                child: const Text('Hapus Profil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
