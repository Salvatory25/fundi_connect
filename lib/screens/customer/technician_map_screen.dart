import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import '../../providers/technician_provider.dart';
import '../../utils/app_colors.dart';
import '../../services/location_service.dart';
import '../../models/technician.dart';
import 'technician_details.dart';
import 'booking_screen.dart';
import '../chat_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TechnicianMapScreen extends StatefulWidget {
  final String? category;
  final String? searchQuery;
  final String? region;

  const TechnicianMapScreen({
    super.key,
    this.category,
    this.searchQuery,
    this.region,
  });

  @override
  State<TechnicianMapScreen> createState() => _TechnicianMapScreenState();
}

class _TechnicianMapScreenState extends State<TechnicianMapScreen> {
  GoogleMapController? _mapController;
  LatLng? _userPosition;
  String _userAddress = 'Fetching your location...';
  bool _isLoading = true;
  Technician? _selectedTech;
  Set<Polyline> _polylines = {};
  Map<String, LatLng> _techPositions = {};

  final LocationService _locationService = LocationService();
  final LatLng _initialPosition = const LatLng(-6.7924, 39.2083); // Dar es Salaam

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _determinePosition();
    });
  }

  Future<void> _determinePosition() async {
    setState(() {
      _isLoading = true;
      _polylines.clear();
      _selectedTech = null;
    });

    try {
      final locationData = await _locationService.getCurrentLocation();
      if (locationData != null && locationData.latitude != null && locationData.longitude != null) {
        _userPosition = LatLng(locationData.latitude!, locationData.longitude!);
        final address = await _locationService.getAddressFromLatLng(
          locationData.latitude!,
          locationData.longitude!,
        );
        if (mounted) {
          setState(() {
            _userAddress = address;
          });
        }
      } else {
        // Fallback if location disabled/denied
        _userPosition = _initialPosition;
        _userAddress = 'Dar es Salaam, Tanzania';
      }
    } catch (e) {
      debugPrint("Error determining location: $e");
      _userPosition = _initialPosition;
      _userAddress = 'Dar es Salaam, Tanzania';
    }

    await _fetchTechnicians();

    if (_mapController != null) {
      LatLng targetCenter = _userPosition ?? _initialPosition;

      // Focus camera on searched region if specified
      if (widget.region != null && widget.region!.isNotEmpty) {
        final String r = widget.region!.toLowerCase();
        if (r.contains('mbeya')) {
          targetCenter = const LatLng(-8.9000, 33.4500);
        } else if (r.contains('arusha')) {
          targetCenter = const LatLng(-3.3731, 36.6853);
        } else if (r.contains('dar es salaam')) {
          targetCenter = const LatLng(-6.7924, 39.2083);
        } else if (r.contains('mwanza')) {
          targetCenter = const LatLng(-2.5164, 32.9016);
        } else if (r.contains('kilimanjaro')) {
          targetCenter = const LatLng(-3.3444, 37.3396);
        } else if (r.contains('tanga')) {
          targetCenter = const LatLng(-5.0689, 39.0988);
        } else if (r.contains('morogoro')) {
          targetCenter = const LatLng(-6.8278, 37.6591);
        } else if (r.contains('zanzibar')) {
          targetCenter = const LatLng(-6.1659, 39.2026);
        }
      }

      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: targetCenter, zoom: 12),
        ),
      );
    }
  }

  Future<void> _fetchTechnicians() async {
    final provider = Provider.of<TechnicianProvider>(context, listen: false);
    await provider.fetchTechnicians(
      category: widget.category == 'All' ? null : widget.category,
      searchQuery: widget.searchQuery,
      region: widget.region,
    );

    // Initialize mock locations for technicians relative to their registered region
    final LatLng defaultCenter = _userPosition ?? _initialPosition;
    final Map<String, LatLng> positions = {};

    for (var tech in provider.technicians) {
      if (tech.latitude != null && tech.longitude != null) {
        positions[tech.id] = LatLng(tech.latitude!, tech.longitude!);
      } else {
        // Base coordinate fallback depending on technician's region
        LatLng baseCenter = defaultCenter;
        final String loc = tech.location.toLowerCase();
        if (loc.contains('mbeya')) {
          baseCenter = const LatLng(-8.9000, 33.4500);
        } else if (loc.contains('arusha')) {
          baseCenter = const LatLng(-3.3731, 36.6853);
        } else if (loc.contains('dar es salaam')) {
          baseCenter = const LatLng(-6.7924, 39.2083);
        } else if (loc.contains('mwanza')) {
          baseCenter = const LatLng(-2.5164, 32.9016);
        } else if (loc.contains('kilimanjaro') || loc.contains('moshi')) {
          baseCenter = const LatLng(-3.3444, 37.3396);
        } else if (loc.contains('tanga')) {
          baseCenter = const LatLng(-5.0689, 39.0988);
        } else if (loc.contains('morogoro')) {
          baseCenter = const LatLng(-6.8278, 37.6591);
        } else if (loc.contains('zanzibar')) {
          baseCenter = const LatLng(-6.1659, 39.2026);
        }

        // Create a deterministic offset based on hash of id
        final int seed = tech.id.hashCode;
        final double offsetLat = ((seed % 100) / 1000.0) - 0.05; // range [-0.05, 0.05]
        final double offsetLng = (((seed ~/ 100) % 100) / 1000.0) - 0.05;
        positions[tech.id] = LatLng(baseCenter.latitude + offsetLat, baseCenter.longitude + offsetLng);
      }
    }

    if (mounted) {
      setState(() {
        _techPositions = positions;
        _isLoading = false;
      });
    }
  }

  void _drawRoute(LatLng techPosition) {
    if (_userPosition == null) return;

    final double lat1 = _userPosition!.latitude;
    final double lng1 = _userPosition!.longitude;
    final double lat2 = techPosition.latitude;
    final double lng2 = techPosition.longitude;

    // Simulated Manhattan-style grid path for visual appeal
    final LatLng p2 = LatLng(lat1 + (lat2 - lat1) * 0.4, lng1);
    final LatLng p3 = LatLng(lat1 + (lat2 - lat1) * 0.4, lng1 + (lng2 - lng1) * 0.7);
    final LatLng p4 = LatLng(lat2, lng1 + (lng2 - lng1) * 0.7);

    final List<LatLng> points = [
      _userPosition!,
      p2,
      p3,
      p4,
      techPosition,
    ];

    setState(() {
      _polylines = {
        Polyline(
          polylineId: const PolylineId('simulated_route'),
          points: points,
          color: AppColors.primaryBlue,
          width: 5,
          geodesic: true,
        ),
      };
    });

    _fitMapToPoints(_userPosition!, techPosition);
  }

  void _fitMapToPoints(LatLng p1, LatLng p2) {
    if (_mapController == null) return;
    final double minLat = math.min(p1.latitude, p2.latitude);
    final double maxLat = math.max(p1.latitude, p2.latitude);
    final double minLng = math.min(p1.longitude, p2.longitude);
    final double maxLng = math.max(p1.longitude, p2.longitude);

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.005, minLng - 0.005),
          northeast: LatLng(maxLat + 0.005, maxLng + 0.005),
        ),
        80, // Padding in pixels
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = Provider.of<TechnicianProvider>(context);
    final matchingTechs = provider.technicians;

    // Create markers
    final Set<Marker> markers = matchingTechs.map((t) {
      final techPos = _techPositions[t.id] ?? _userPosition ?? _initialPosition;
      final bool isSelected = _selectedTech?.id == t.id;
      return Marker(
        markerId: MarkerId(t.id),
        position: techPos,
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isSelected ? BitmapDescriptor.hueRed : BitmapDescriptor.hueAzure,
        ),
        infoWindow: InfoWindow(
          title: t.user?.fullName ?? 'Technician',
          snippet: '${t.specialization} · ${t.rating} ⭐',
        ),
        onTap: () {
          setState(() {
            _selectedTech = t;
          });
          _drawRoute(techPos);
        },
      );
    }).toSet();

    return Scaffold(
      body: Stack(
        children: [
          // The Google Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _userPosition ?? _initialPosition,
              zoom: 12,
            ),
            markers: markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              if (_userPosition != null) {
                _mapController!.animateCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(target: _userPosition!, zoom: 13),
                  ),
                );
              }
            },
          ),

          // Floating Top Routing Box
          _buildTopFloatingCard(l10n),

          // Sliding Bottom panel
          if (_isLoading)
            const Align(
              alignment: Alignment.bottomCenter,
              child: Card(
                margin: EdgeInsets.all(20),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Text('Finding technicians near you...'),
                    ],
                  ),
                ),
              ),
            )
          else
            _buildBottomPanel(matchingTechs, l10n),
        ],
      ),
    );
  }

  Widget _buildTopFloatingCard(AppLocalizations? l10n) {
    String displayService = widget.category ?? 'Any';
    String displayLocation = widget.region ?? _userAddress;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.successGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'From: My Location',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.grayText,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 3),
                          child: CustomPaint(
                            size: const Size(1, 12),
                            painter: DashLinePainter(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: AppColors.primaryBlue),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Service: $displayService in $displayLocation',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.autorenew, color: AppColors.primaryBlue),
                    onPressed: _determinePosition,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel(List<Technician> matchingTechs, AppLocalizations? l10n) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 15,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: _selectedTech == null
              ? _buildTechniciansList(matchingTechs, l10n)
              : _buildSelectedTechnicianDetail(l10n),
        ),
      ),
    );
  }

  Widget _buildTechniciansList(List<Technician> matchingTechs, AppLocalizations? l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.borderGray,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n?.technicians ?? 'Available Technicians',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${matchingTechs.length} found',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        matchingTechs.isEmpty
            ? Container(
                height: 120,
                alignment: Alignment.center,
                child: Text(
                  l10n?.noTechniciansFound ?? 'No technicians found in this area',
                  style: const TextStyle(color: AppColors.grayText),
                ),
              )
            : SizedBox(
                height: 140,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: matchingTechs.length,
                  itemBuilder: (context, index) {
                    final tech = matchingTechs[index];
                    final techPos = _techPositions[tech.id] ?? _userPosition ?? _initialPosition;

                    final double distance = _userPosition != null
                        ? LocationService.calculateDistance(
                            _userPosition!.latitude,
                            _userPosition!.longitude,
                            techPos.latitude,
                            techPos.longitude,
                          )
                        : 1.5 + (tech.id.hashCode % 5) * 0.8;

                    return Container(
                      width: 280,
                      margin: const EdgeInsets.only(right: 16),
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedTech = tech;
                            });
                            _drawRoute(techPos);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 28,
                                      backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                                      child: const Icon(Icons.person, size: 32, color: AppColors.primaryBlue),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.star, size: 14, color: AppColors.warningYellow),
                                        const SizedBox(width: 2),
                                        Text(
                                          tech.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        tech.user?.fullName ?? 'Technician',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.darkText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        tech.specialization,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.primaryBlue,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on, size: 12, color: AppColors.grayText),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              l10n != null
                                                  ? l10n.distanceAway(distance.toStringAsFixed(1))
                                                  : '${distance.toStringAsFixed(1)} km away',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.grayText,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.grayText),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ],
    );
  }

  Widget _buildSelectedTechnicianDetail(AppLocalizations? l10n) {
    if (_selectedTech == null) return const SizedBox.shrink();

    final tech = _selectedTech!;
    final techPos = _techPositions[tech.id] ?? _userPosition ?? _initialPosition;
    final double distance = _userPosition != null
        ? LocationService.calculateDistance(
            _userPosition!.latitude,
            _userPosition!.longitude,
            techPos.latitude,
            techPos.longitude,
          )
        : 1.2;

    final int etaMinutes = math.max(3, (distance * 2.0).round());
    final int estimatePrice = 10000 + (tech.experience.replaceAll(RegExp(r'\D'), '').isNotEmpty
        ? int.parse(tech.experience.replaceAll(RegExp(r'\D'), '')) * 1000
        : 5000);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
              onPressed: () {
                setState(() {
                  _selectedTech = null;
                  _polylines.clear();
                });
                if (_userPosition != null) {
                  _mapController?.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(target: _userPosition!, zoom: 13),
                    ),
                  );
                }
              },
            ),
            const Text(
              'Confirm Professional',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TechnicianDetailsScreen(technician: tech),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                child: const Icon(Icons.person, size: 36, color: AppColors.primaryBlue),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tech.user?.fullName ?? 'Technician',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: AppColors.warningYellow),
                      const SizedBox(width: 4),
                      Text(
                        tech.rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${tech.experience} exp)',
                        style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: AppColors.successGreen,
                    child: Icon(Icons.call, color: Colors.white, size: 20),
                  ),
                  onPressed: () async {
                    final phone = tech.user?.phone ?? '';
                    if (phone.isNotEmpty) {
                      final uri = Uri.parse('tel:$phone');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    }
                  },
                ),
                IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: AppColors.primaryBlue,
                    child: Icon(Icons.chat, color: Colors.white, size: 20),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          receiverId: tech.id,
                          receiverName: tech.user?.fullName ?? 'Technician',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildInfoCol(Icons.access_time, 'Arriving in', '$etaMinutes mins'),
            _buildInfoCol(Icons.directions_car, 'Distance', '${distance.toStringAsFixed(1)} km'),
            _buildInfoCol(Icons.payments_outlined, 'Est. Cost', 'TZS ${estimatePrice.toString()}'),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingScreen(technician: tech),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 3,
            ),
            child: const Text(
              'Confirm Booking',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCol(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.grayText),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText),
        ),
      ],
    );
  }
}

class DashLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashHeight = 3, dashSpace = 2, startY = 0;
    final paint = Paint()
      ..color = AppColors.grayText
      ..strokeWidth = 1.5;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
