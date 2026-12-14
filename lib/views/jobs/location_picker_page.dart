import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../common/widgets.dart';
import 'job_map.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});
  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng? _point = const LatLng(-7.4214, 109.2312);
  bool _locating = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pilih Lokasi')),
    body: Stack(
      children: [
        Positioned.fill(
          child: JobMap(
            point: _point!,
            onTap: (point) => setState(() => _point = point),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: FloatingActionButton.small(
            heroTag: 'current-location',
            onPressed: _locating ? null : _useCurrentLocation,
            child: _locating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 20,
          child: FilledButton(
            onPressed: () => Navigator.pop(context, _point),
            child: const Text('Gunakan Lokasi Ini'),
          ),
        ),
      ],
    ),
  );

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi belum diberikan.');
      }
      final position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() => _point = LatLng(position.latitude, position.longitude));
      }
    } catch (error) {
      if (mounted) showAppMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }
}
