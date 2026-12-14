import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../common/widgets.dart';

class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _address = TextEditingController(text: widget.profile.address);
  bool _busy = false;
  final _authViewModel = AuthViewModel();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Lengkapi Profil'),
      actions: [
        IconButton(
          tooltip: 'Keluar',
          onPressed: _authViewModel.signOut,
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(22),
              shrinkWrap: true,
              children: [
                const Text(
                  'Satu langkah lagi',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tambahkan nomor telepon dan alamat agar komunitas bisa berkoordinasi.',
                  style: TextStyle(color: appMuted),
                ),
                const SizedBox(height: 18),
                AppField(controller: _name, label: 'Nama Lengkap'),
                const SizedBox(height: 14),
                AppField(
                  controller: _phone,
                  label: 'Nomor HP',
                  keyboard: TextInputType.phone,
                  validator: (value) =>
                      RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value?.trim() ?? '')
                      ? null
                      : 'Nomor HP harus 10–15 digit.',
                ),
                const SizedBox(height: 14),
                AppField(
                  controller: _address,
                  label: 'Alamat Lengkap',
                  lines: 3,
                  validator: (value) => (value?.trim().length ?? 0) >= 5
                      ? null
                      : 'Lengkapi alamatmu.',
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const CircularProgressIndicator()
                      : const Text('Simpan Profil'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      if (_name.text.trim().length < 2) {
        throw Exception('Nama minimal 2 karakter.');
      }
      final updated = UserProfile(
        id: widget.profile.id,
        name: _name.text,
        email: widget.profile.email,
        phone: _phone.text,
        address: _address.text,
        photoUrl: widget.profile.photoUrl,
        verified: widget.profile.verified,
        role: widget.profile.role,
        active: widget.profile.active,
      );
      await _authViewModel.saveProfile(updated);
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
