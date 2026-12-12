import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/activity_model.dart';
import '../services/location_service.dart';

class CampusMapPage extends StatelessWidget {
  final List<ActivityModel> activities;
  final LatLng? focusLocation;

  const CampusMapPage({
    super.key,
    required this.activities,
    this.focusLocation,
  });

  @override
  Widget build(BuildContext context) {
    final LatLng campusCenter = LatLng(
      LocationService.campusLatitude,
      LocationService.campusLongitude,
    );

    // Filter hanya aktivitas yang memiliki koordinat GPS
    final geoActivities = activities
        .where((item) => item.latitude != null && item.longitude != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Lokasi & Geotag Aktivitas'),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: focusLocation ?? campusCenter,
          initialZoom: 15.5,
        ),
        children: [
          // 1. Layer Peta Dasar (OpenStreetMap)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.campusgo',
          ),

          // 2. Layer Radius Area Kampus (Geofence 500 Meter)
          CircleLayer(
            circles: [
              CircleMarker(
                point: campusCenter,
                radius: LocationService.allowedRadiusMeters,
                useRadiusInMeter: true,
                color: Colors.blue.withValues(alpha: 0.15),
                borderColor: Colors.blue,
                borderStrokeWidth: 2,
              ),
            ],
          ),

          // 3. Layer Marker Kampus & Titik Aktivitas Mahasiswa
          MarkerLayer(
            markers: [
              // Marker Pusat Kampus
              Marker(
                point: campusCenter,
                width: 80,
                height: 80,
                child: const Column(
                  children: [
                    Icon(Icons.account_balance, color: Colors.blue, size: 36),
                    Text(
                      'Kampus',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        backgroundColor: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              // Marker untuk setiap aktivitas yang memiliki koordinat GPS
              ...geoActivities.map((activity) {
                return Marker(
                  point: LatLng(activity.latitude!, activity.longitude!),
                  width: 110,
                  height: 75,
                  child: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${activity.title} (${activity.latitude!.toStringAsFixed(4)}, ${activity.longitude!.toStringAsFixed(4)})',
                          ),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 36,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            activity.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}