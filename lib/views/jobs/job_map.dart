import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../common/widgets.dart';

class JobMap extends StatelessWidget {
  const JobMap({super.key, required this.point, this.onTap});
  final LatLng point;
  final ValueChanged<LatLng>? onTap;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 14,
        onTap: onTap == null ? null : (_, location) => onTap!(location),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.pemmob.tulungin',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: 42,
              height: 52,
              child: const Icon(Icons.location_on, size: 42, color: appInk),
            ),
          ],
        ),
        const RichAttributionWidget(
          attributions: [TextSourceAttribution('OpenStreetMap contributors')],
        ),
      ],
    ),
  );
}
