import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import '../../models.dart';
import '../../data.dart';
import '../../viewmodels/job_viewmodel.dart';
import '../common/widgets.dart';
import 'location_picker_page.dart';

class CreateJobPage extends StatefulWidget {
  const CreateJobPage({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<CreateJobPage> createState() => _CreateJobPageState();
}

class _CreateJobPageState extends State<CreateJobPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _fee = TextEditingController();
  String? _category;
  DateTime? _dateTime;
  LatLng? _point;
  bool _busy = false;

  final _jobViewModel = JobViewModel();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _fee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Buat Permintaan')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          AppField(controller: _title, label: 'Judul Permintaan', max: 100),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: TulunginData.jobCategories
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            validator: (value) =>
                value == null ? 'Pilih kategori bantuan.' : null,
            onChanged: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: 14),
          AppField(
            controller: _description,
            label: 'Detail Kebutuhan',
            max: 2000,
            lines: 4,
          ),
          const SizedBox(height: 14),
          AppField(controller: _location, label: 'Lokasi (Alamat)', max: 250),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _chooseLocation,
            icon: const Icon(Icons.map_outlined),
            label: Text(
              _point == null
                  ? 'Pilih Titik Lokasi pada Peta'
                  : 'Koordinat: ${_point!.latitude.toStringAsFixed(4)}, ${_point!.longitude.toStringAsFixed(4)}',
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _chooseDateTime,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              _dateTime == null
                  ? 'Pilih tanggal dan waktu'
                  : DateFormat(
                      'd MMM yyyy · HH.mm',
                      'id_ID',
                    ).format(_dateTime!),
            ),
          ),
          const SizedBox(height: 14),
          AppField(
            controller: _fee,
            label: 'Upah Jasa (Rp)',
            keyboard: TextInputType.number,
            validator: (value) {
              final amount = int.tryParse(value ?? '');
              if (amount == null || amount < 1000 || amount > 100000000) {
                return 'Upah harus Rp1.000–Rp100.000.000.';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _busy ? null : _publish,
            child: _busy
                ? const CircularProgressIndicator()
                : const Text('Terbitkan Permintaan'),
          ),
        ],
      ),
    ),
  );

  Future<void> _chooseDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 3),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;
    setState(
      () => _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _chooseLocation() async {
    final point = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (_) => const LocationPickerPage()),
    );
    if (point != null) setState(() => _point = point);
  }

  Future<void> _publish() async {
    if (!_form.currentState!.validate()) return;
    if (_dateTime == null || !_dateTime!.isAfter(DateTime.now())) {
      showAppMessage(context, 'Pilih tanggal dan waktu yang akan datang.');
      return;
    }
    if (_location.text.trim().isEmpty) {
      showAppMessage(context, 'Lengkapi lokasi atau pilih alamat.');
      return;
    }
    setState(() => _busy = true);
    try {
      final id = await _jobViewModel.createJob(
        requester: widget.profile,
        title: _title.text,
        category: _category!,
        description: _description.text,
        location: _location.text,
        scheduledAt: DateFormat(
          'd MMMM yyyy · HH.mm',
          'id_ID',
        ).format(_dateTime!),
        fee: int.parse(_fee.text),
        latitude: _point?.latitude,
        longitude: _point?.longitude,
      );
      if (!mounted) return;
      showAppMessage(context, 'Permintaan berhasil diterbitkan · $id');
      Navigator.pop(context);
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
