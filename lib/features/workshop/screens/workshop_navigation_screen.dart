import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/workshop_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class WorkshopNavigationScreen extends StatefulWidget {
  final WorkshopModel workshop;

  const WorkshopNavigationScreen({super.key, required this.workshop});

  @override
  State<WorkshopNavigationScreen> createState() => _WorkshopNavigationScreenState();
}

class _WorkshopNavigationScreenState extends State<WorkshopNavigationScreen> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;
  List<LatLng> _routePoints = [];
  bool _isLoading = true;
  String _statusMessage = 'Mendapatkan lokasi Anda...';
  double _distanceKm = 0.0;
  int _durationMin = 0;

  @override
  void initState() {
    super.initState();
    _initNavigation();
  }

  Future<void> _initNavigation() async {
    try {
      // 1. Get GPS Location
      final position = await _getCurrentLocation();
      
      LatLng userLatLng;
      if (position == null) {
        // Fallback to Jember coordinate ONLY if GPS is completely unavailable/disabled
        userLatLng = const LatLng(-8.1583, 113.7175);
      } else {
        // Use the actual phone/device current location directly
        userLatLng = LatLng(position.latitude, position.longitude);
      }

      // Route to the selected workshop's coordinates dynamically
      final workshopLatLng = LatLng(widget.workshop.latitude, widget.workshop.longitude);

      if (!mounted) return;
      setState(() {
        _userLocation = userLatLng;
        _statusMessage = 'Menghitung rute tercepat...';
      });

      // 2. Fetch OSRM Route
      await _fetchRoute(userLatLng, workshopLatLng);

      // 3. Zoom map to fit both bounds
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitMapBounds(userLatLng, workshopLatLng);
      });
    } catch (e) {
      debugPrint('Navigation error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _statusMessage = 'Terjadi kesalahan sistem navigasi.';
        });
      }
    }
  }

  Future<Position?> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      if (permission == LocationPermission.deniedForever) return null;

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
    } catch (e) {
      debugPrint('Geolocator error: $e');
      return null;
    }
  }

  Future<void> _fetchRoute(LatLng start, LatLng end) async {
    final url = 'https://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=full&geometries=geojson';

    try {
      final response = await http.get(Uri.parse(url), headers: {
        'User-Agent': 'MontirGoApp/1.0 (contact: support@montirgo.com)'
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List;

        if (routes.isNotEmpty) {
          final route = routes.first;
          final geometry = route['geometry'];
          final coordinates = geometry['coordinates'] as List;

          final List<LatLng> points = coordinates.map((coord) {
            final lng = double.parse(coord[0].toString());
            final lat = double.parse(coord[1].toString());
            return LatLng(lat, lng);
          }).toList();

          final double distMeters = double.parse(route['distance'].toString());
          final double durationSeconds = double.parse(route['duration'].toString());

          if (mounted) {
            setState(() {
              _routePoints = points;
              _distanceKm = distMeters / 1000.0;
              _durationMin = (durationSeconds / 60.0).round();
              _isLoading = false;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('Error fetching OSRM route: $e');
    }

    // Fallback: straight line if routing api fails
    if (mounted) {
      setState(() {
        _routePoints = [start, end];
        _distanceKm = Geolocator.distanceBetween(
              start.latitude, start.longitude, end.latitude, end.longitude) /
            1000.0;
        _durationMin = (_distanceKm * 2.5).round(); // approximation
        _isLoading = false;
      });
    }
  }

  void _fitMapBounds(LatLng p1, LatLng p2) {
    final double minLat = p1.latitude < p2.latitude ? p1.latitude : p2.latitude;
    final double maxLat = p1.latitude > p2.latitude ? p1.latitude : p2.latitude;
    final double minLng = p1.longitude < p2.longitude ? p1.longitude : p2.longitude;
    final double maxLng = p1.longitude > p2.longitude ? p1.longitude : p2.longitude;

    // Apply some padding to bounds
    final bounds = LatLngBounds(
      LatLng(minLat - 0.005, minLng - 0.005),
      LatLng(maxLat + 0.005, maxLng + 0.005),
    );

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final workshopLatLng = LatLng(widget.workshop.latitude, widget.workshop.longitude);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rute Navigasi'),
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.secondary),
                  const SizedBox(height: 16),
                  Text(_statusMessage, style: AppTextStyles.bodyMedium),
                ],
              ),
            )
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: workshopLatLng,
                    initialZoom: 14.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                      userAgentPackageName: 'com.montirgo.app',
                    ),
                    if (_routePoints.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _routePoints,
                            strokeWidth: 5.0,
                            color: Colors.blue.shade600,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        // User position marker
                        if (_userLocation != null)
                          Marker(
                            point: _userLocation!,
                            width: 50,
                            height: 50,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.3),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: const BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        // Workshop position marker
                        Marker(
                          point: workshopLatLng,
                          width: 60,
                          height: 60,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.store_rounded,
                                color: isDark ? AppColors.secondary : AppColors.primary,
                                size: 36,
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: const [
                                    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                                  ],
                                ),
                                child: Text(
                                  widget.workshop.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Navigation Info Overlay Card
                Positioned(
                  bottom: 24,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadow.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.navigation_rounded, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.workshop.name,
                                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.workshop.address,
                                    style: AppTextStyles.captionLarge.copyWith(color: AppColors.textSecondary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Jarak Perjalanan', style: AppTextStyles.captionLarge.copyWith(color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  '${_distanceKm.toStringAsFixed(1)} km',
                                  style: AppTextStyles.headingMedium.copyWith(color: AppColors.primary),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Estimasi Waktu', style: AppTextStyles.captionLarge.copyWith(color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  '$_durationMin menit',
                                  style: AppTextStyles.headingMedium.copyWith(color: AppColors.secondary),
                                ),
                              ],
                            ),
                          ],
                        ),

                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
