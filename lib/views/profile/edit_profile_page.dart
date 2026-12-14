import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../common/widgets.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _address = TextEditingController(text: widget.profile.address);
  String? _photoUrl;
  bool _busy = false;

  final _authViewModel = AuthViewModel();
  final _jobViewModel = JobViewModel();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit Profil')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Center(
          child: Column(
            children: [
              AppAvatar(url: _photoUrl ?? widget.profile.photoUrl, size: 96),
              TextButton.icon(
                onPressed: _busy ? null : _pickPhoto,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Ganti Foto Profil'),
              ),
            ],
          ),
        ),
        AppField(controller: _name, label: 'Nama Lengkap'),
        const SizedBox(height: 14),
        AppField(
          controller: _email,
          label: 'Email',
          keyboard: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        AppField(
          controller: _phone,
          label: 'Nomor HP',
          keyboard: TextInputType.phone,
        ),
        const SizedBox(height: 14),
        AppField(controller: _address, label: 'Alamat Lengkap', lines: 3),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const CircularProgressIndicator()
              : const Text('Simpan Perubahan'),
        ),
      ],
    ),
  );

  Future<void> _pickPhoto() async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      setState(() => _busy = true);
      final url = await _jobViewModel.uploadImage(bytes, file.name);
      setState(() => _photoUrl = url);
      if (mounted) showAppMessage(context, 'Foto profil berhasil diunggah.');
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final profile = UserProfile(
        id: widget.profile.id,
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        address: _address.text,
        photoUrl: _photoUrl ?? widget.profile.photoUrl,
        role: widget.profile.role,
        verified: widget.profile.verified,
        active: widget.profile.active,
      );
      if (profile.name.trim().length < 2) {
        throw Exception('Nama minimal 2 karakter.');
      }
      if (!RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      ).hasMatch(profile.email.trim())) {
        throw Exception('Format email belum benar.');
      }
      if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(profile.phone.trim())) {
        throw Exception('Nomor HP harus 10–15 digit.');
      }
      if (profile.address.trim().length < 5) {
        throw Exception('Lengkapi alamatmu.');
      }
      await _authViewModel.saveProfile(profile);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
