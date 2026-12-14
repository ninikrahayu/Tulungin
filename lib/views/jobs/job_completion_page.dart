import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../models.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../common/widgets.dart';

class JobCompletionPage extends StatefulWidget {
  const JobCompletionPage({
    super.key,
    required this.job,
    required this.profile,
  });
  final UserJob job;
  final UserProfile profile;

  @override
  State<JobCompletionPage> createState() => _JobCompletionPageState();
}

class _JobCompletionPageState extends State<JobCompletionPage> {
  bool _busy = false;
  String? _workProof;
  String? _paymentProof;
  final _jobViewModel = JobViewModel();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Konfirmasi Penyelesaian')),
    body: StreamBuilder<List<UserJob>>(
      stream: _jobViewModel.jobsStream,
      builder: (context, snapshot) {
        final job =
            snapshot.data
                ?.where((item) => item.id == widget.job.id)
                .firstOrNull ??
            widget.job;
        final isHelper = job.helperId == widget.profile.id;
        final isRequester = job.requesterId == widget.profile.id;
        return ListView(
          padding: const EdgeInsets.all(22),
          children: [
            StatusPill(status: job.status),
            const SizedBox(height: 16),
            _ProofSection(
              title: 'Bukti Pekerjaan (dari Penulung)',
              remoteUrl: job.proofUri,
              fileName: job.proofName,
              selectedFile: _workProof,
              canUpload: isHelper,
              busy: _busy,
              onChoose: () => _chooseAndUpload(job, payment: false),
            ),
            const SizedBox(height: 18),
            _ProofSection(
              title: 'Bukti Pembayaran (dari Peminta)',
              remoteUrl: job.paymentProofUri,
              fileName: job.paymentProofName,
              selectedFile: _paymentProof,
              canUpload: isRequester,
              busy: _busy,
              onChoose: () => _chooseAndUpload(job, payment: true),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed:
                  _busy ||
                      (job.proofUri ?? '').isEmpty ||
                      (job.paymentProofUri ?? '').isEmpty
                  ? null
                  : () => performAsyncAction(
                      context,
                      () => _jobViewModel.confirmCompletion(job, widget.profile),
                      success: 'Konfirmasi selesai berhasil disimpan.',
                    ),
              child: const Text('Konfirmasi Selesai'),
            ),
            if (job.status == JobStatus.completed)
              const Padding(
                padding: EdgeInsets.all(14),
                child: Text('Pekerjaan sudah selesai dan dikonfirmasi.'),
              ),
            if ((job.proofUri ?? '').isEmpty ||
                (job.paymentProofUri ?? '').isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Kedua pihak perlu mengirim bukti sebelum konfirmasi.',
                  style: TextStyle(color: appMuted),
                ),
              ),
          ],
        );
      },
    ),
  );

  Future<void> _chooseAndUpload(UserJob job, {required bool payment}) async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      setState(() {
        _busy = true;
        if (payment) {
          _paymentProof = file.name;
        } else {
          _workProof = file.name;
        }
      });
      final url = await _jobViewModel.uploadImage(bytes, file.name);
      await _jobViewModel.submitProof(
        job,
        widget.profile,
        url,
        file.name,
        payment: payment,
      );
      if (mounted) {
        showAppMessage(
          context,
          payment
              ? 'Bukti pembayaran berhasil diunggah.'
              : 'Bukti pekerjaan berhasil diunggah.',
        );
      }
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          if (payment) {
            _paymentProof = null;
          } else {
            _workProof = null;
          }
        });
      }
    }
  }
}

class _ProofSection extends StatelessWidget {
  const _ProofSection({
    required this.title,
    required this.remoteUrl,
    required this.fileName,
    required this.selectedFile,
    required this.canUpload,
    required this.busy,
    required this.onChoose,
  });
  final String title;
  final String? remoteUrl;
  final String? fileName;
  final String? selectedFile;
  final bool canUpload;
  final bool busy;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 10),
      if ((remoteUrl ?? '').isNotEmpty)
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            remoteUrl!,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => InfoCard(
              label: 'Bukti tersimpan',
              value: fileName ?? remoteUrl!,
            ),
          ),
        )
      else
        InfoCard(
          label: 'Status Bukti',
          value:
              selectedFile ??
              (canUpload ? 'Pilih foto bukti.' : 'Belum ada bukti.'),
        ),
      if (canUpload && (remoteUrl ?? '').isEmpty)
        OutlinedButton.icon(
          onPressed: busy ? null : onChoose,
          icon: const Icon(Icons.upload_file),
          label: Text(busy ? 'Mengunggah...' : 'Pilih dan Kirim Foto'),
        ),
    ],
  );
}
