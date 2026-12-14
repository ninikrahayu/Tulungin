import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../models.dart';
import '../../data.dart';
import '../common/widgets.dart';

class BrowseTab extends StatefulWidget {
  const BrowseTab({
    super.key,
    required this.profile,
    required this.jobs,
    required this.applications,
    required this.onOpen,
  });

  final UserProfile profile;
  final List<UserJob> jobs;
  final List<JobApplication> applications;
  final ValueChanged<UserJob> onOpen;

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  final _search = TextEditingController();
  String _category = 'Semua kategori';
  String _distance = 'Semua jarak';
  LatLng? _currentLocation;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maximum = switch (_distance) {
      'Maksimal 2 km' => 2.0,
      'Maksimal 5 km' => 5.0,
      'Maksimal 10 km' => 10.0,
      _ => double.infinity,
    };
    final jobs = widget.jobs.where((job) {
      final query = _search.text.toLowerCase();
      return job.status == JobStatus.available &&
          job.requesterId != widget.profile.id &&
          (query.isEmpty ||
              '${job.title} ${job.category} ${job.location}'
                  .toLowerCase()
                  .contains(query)) &&
          (_category == 'Semua kategori' || job.category == _category) &&
          (_distance == 'Semua jarak' ||
              (_currentLocation != null &&
                  (job.locationLat != null && job.locationLng != null
                          ? Geolocator.distanceBetween(
                                  _currentLocation!.latitude,
                                  _currentLocation!.longitude,
                                  job.locationLat!,
                                  job.locationLng!,
                                ) /
                                1000
                          : job.distanceKm) <=
                      maximum));
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 92),
      children: [
        TextField(
          controller: _search,
          decoration: const InputDecoration(
            labelText: 'Cari Job',
            hintText: 'Cari pekerjaan...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _showFilters,
          icon: const Icon(Icons.tune),
          label: Text('Filter · $_category · $_distance'),
        ),
        const SizedBox(height: 12),
        Text(
          'Job Tersedia (${jobs.length})',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (jobs.isEmpty)
          const EmptyState(
            title: 'Job tidak ditemukan',
            message: 'Coba kata kunci lain atau ubah filter.',
          )
        else
          ...jobs.map(
            (job) => JobCard(job: job, onTap: () => widget.onOpen(job)),
          ),
      ],
    );
  }

  Future<void> _showFilters() async {
    var category = _category;
    var distance = _distance;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Filter Job',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: ['Semua kategori', ...TulunginData.jobCategories]
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setSheetState(() => category = value ?? category),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: distance,
                  decoration: const InputDecoration(labelText: 'Jarak'),
                  items:
                      [
                            'Semua jarak',
                            'Maksimal 2 km',
                            'Maksimal 5 km',
                            'Maksimal 10 km',
                          ]
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),
                  onChanged: (value) async {
                    final selected = value ?? distance;
                    if (selected == 'Semua jarak') {
                      setSheetState(() => distance = selected);
                      return;
                    }
                    try {
                      var permission = await Geolocator.checkPermission();
                      if (permission == LocationPermission.denied) {
                        permission = await Geolocator.requestPermission();
                      }
                      final granted =
                          permission == LocationPermission.always ||
                          permission == LocationPermission.whileInUse;
                      if (!granted) {
                        if (context.mounted) {
                          showAppMessage(
                            context,
                            'Izinkan akses lokasi untuk memfilter jarak.',
                          );
                        }
                        return;
                      }
                      final position = await Geolocator.getCurrentPosition();
                      if (!mounted) return;
                      setState(
                        () => _currentLocation = LatLng(
                          position.latitude,
                          position.longitude,
                        ),
                      );
                      setSheetState(() => distance = selected);
                    } catch (error) {
                      if (context.mounted) showAppMessage(context, friendlyError(error));
                    }
                  },
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _category = category;
                      _distance = distance;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Terapkan Filter'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _category = 'Semua kategori';
                      _distance = 'Semua jarak';
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Reset Filter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
