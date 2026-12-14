import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../common/widgets.dart';

class ProfileTab extends StatelessWidget {
  ProfileTab({
    super.key,
    required this.profile,
    required this.onLogout,
    required this.onEdit,
    required this.onSupport,
    required this.onChats,
  });

  final UserProfile profile;
  final VoidCallback onLogout;
  final VoidCallback onEdit;
  final VoidCallback onSupport;
  final VoidCallback onChats;

  final _authViewModel = AuthViewModel();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Card(
        color: appMint,
        child: ListTile(
          leading: AppAvatar(url: profile.photoUrl, size: 52),
          title: Text(
            profile.name.isEmpty ? 'Pengguna' : profile.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            profile.verified ? 'Akun terverifikasi' : 'Belum terverifikasi',
          ),
        ),
      ),
      if (!profile.verified)
        ActionTile(
          icon: Icons.verified_user_outlined,
          title: 'Verifikasi Email',
          onTap: () async {
            try {
              final verified = await _authViewModel.refreshEmailVerification();
              if (context.mounted) {
                showAppMessage(
                  context,
                  verified
                      ? 'Email berhasil diverifikasi.'
                      : 'Email verifikasi dikirim. Periksa inbox, lalu kembali ke halaman profil.',
                );
              }
            } catch (error) {
              if (context.mounted) showAppMessage(context, friendlyError(error));
            }
          },
        ),
      InfoCard(label: 'Email', value: profile.email),
      InfoCard(label: 'Nomor HP', value: profile.phone),
      InfoCard(label: 'Alamat', value: profile.address),
      const SizedBox(height: 10),
      FilledButton.icon(
        onPressed: onEdit,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Edit Profil'),
      ),
      const SizedBox(height: 14),
      const Text(
        'Layanan lainnya',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      ActionTile(
        icon: Icons.chat_bubble_outline,
        title: 'Chat',
        onTap: onChats,
      ),
      ActionTile(
        icon: Icons.support_agent,
        title: 'Bantuan',
        onTap: onSupport,
      ),
      OutlinedButton.icon(
        onPressed: onLogout,
        icon: const Icon(Icons.logout),
        label: const Text('Keluar'),
      ),
    ],
  );
}
