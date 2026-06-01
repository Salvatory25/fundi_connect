import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../providers/technician_provider.dart';
import '../../utils/app_colors.dart';
import 'technician_details.dart';

class TechnicianMapScreen extends StatefulWidget {
  const TechnicianMapScreen({super.key});

  @override
  State<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends State<TechnicianMapScreen> {
  final LatLng _initialPosition = const LatLng(-6.7924, 39.2083); // Dar es Salaam

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Technicians Near You'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: Consumer<TechnicianProvider>(
        builder: (context, provider, child) {
          final Set<Marker> markers = provider.verifiedTechnicians
              .where((t) => t.latitude != null && t.longitude != null)
              .map((t) {
            return Marker(
              markerId: MarkerId(t.id),
              position: LatLng(t.latitude!, t.longitude!),
              infoWindow: InfoWindow(
                title: t.user?.fullName ?? 'Technician',
                snippet: t.specialization,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TechnicianDetailsScreen(technician: t),
                    ),
                  );
                },
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
            );
          }).toSet();

          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _initialPosition,
              zoom: 12,
            ),
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            mapToolbarEnabled: true,
          );
        },
      ),
    );
  }
}
