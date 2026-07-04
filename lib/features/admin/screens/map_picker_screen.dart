import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../workshop/providers/workshop_provider.dart';

class MapPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final String? editingWorkshopId;

  const MapPickerScreen({super.key, this.initialLocation, this.editingWorkshopId});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();
  LatLng _selectedLocation = const LatLng(-8.172111, 113.699539); // Default Jember, Jawa Timur
  bool _isLoadingLocation = true;
  bool _isSearching = false;
  List<dynamic> _searchResults = [];
  String? _selectedPlaceName;
  String? _selectedPlaceAddress;
  Timer? _debounce;
  LatLng? _lastGeocodedLocation;
  bool _isGeocoding = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) {
      _selectedLocation = widget.initialLocation!;
      _isLoadingLocation = false;
      _reverseGeocode(_selectedLocation);
    } else {
      _getCurrentLocation();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      _searchPlace(query, autoMove: false);
    });
  }

  Future<void> _searchPlace(String query, {bool autoMove = true}) async {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      // Prioritize Jember (viewbox) and restrict to Indonesia (countrycodes)
      final response = await http.get(Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=5&countrycodes=id&viewbox=113.3,-8.5,114.1,-7.9'
      ), headers: {'User-Agent': 'MontirGoAdminApp/1.0 (contact: support@montirgo.com)'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        setState(() {
          _searchResults = data;
        });

        // Automatically move map to the first result if available and autoMove is true
        if (data.isNotEmpty) {
          final first = data.first;
          final lat = double.tryParse(first['lat'].toString()) ?? 0.0;
          final lon = double.tryParse(first['lon'].toString()) ?? 0.0;
          final pos = LatLng(lat, lon);
          
          if (autoMove) {
            setState(() {
              _selectedLocation = pos;
              _selectedPlaceName = first['name'] ?? first['display_name'];
              _selectedPlaceAddress = first['display_name'];
              _searchResults = []; // Hide search results
              _searchCtrl.text = first['name'] ?? first['display_name'];
              _lastGeocodedLocation = pos;
            });
            _mapController.move(pos, 16.0);
            FocusScope.of(context).unfocus();
          }
        } else {
          if (autoMove && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Lokasi tidak ditemukan. Coba cari nama jalan, kelurahan, atau kecamatan.'),
                backgroundColor: AppColors.warning,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              )
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error search map: $e');
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  Future<void> _reverseGeocode(LatLng location) async {
    if (mounted) {
      setState(() => _isGeocoding = true);
    }
    final url = 'https://nominatim.openstreetmap.org/reverse?lat=${location.latitude}&lon=${location.longitude}&format=json';
    try {
      final response = await http.get(Uri.parse(url), headers: {
        'User-Agent': 'MontirGoAdminApp/1.0 (contact: support@montirgo.com)'
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _selectedPlaceName = data['name'] ?? data['display_name'].toString().split(',')[0];
            _selectedPlaceAddress = data['display_name'];
            _searchCtrl.text = _selectedPlaceName ?? '';
            _lastGeocodedLocation = location;
          });
        }
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
    } finally {
      if (mounted) {
        setState(() => _isGeocoding = false);
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });
      _mapController.move(_selectedLocation, 15.0);
    } catch (e) {
      setState(() => _isLoadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text('Pilih Lokasi Bengkel', style: AppTextStyles.headingMedium.copyWith(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoadingLocation
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedLocation,
                    initialZoom: 15.0,
                    onPositionChanged: (position, hasGesture) {
                      if (hasGesture && position.center != null) {
                        setState(() {
                          _selectedLocation = position.center!;
                          _searchResults = []; // Hide search results when user manually drags map
                          _selectedPlaceName = null;
                          _selectedPlaceAddress = null;
                        });

                        // Debounce reverse geocoding to 1 second after dragging stops
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 1000), () {
                          _reverseGeocode(position.center!);
                        });
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                      userAgentPackageName: 'com.montirgo.app',
                    ),
                    MarkerLayer(
                      markers: Provider.of<WorkshopProvider>(context, listen: false)
                          .workshops
                          .where((w) => w.id != widget.editingWorkshopId)
                          .map((w) {
                        return Marker(
                          point: LatLng(w.latitude, w.longitude),
                          width: 100,
                          height: 80,
                          child: GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${w.name}\n${w.address}'),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                )
                              );
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.store_rounded,
                                  color: Colors.blueAccent,
                                  size: 32,
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.blueAccent, width: 1),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                                    ],
                                  ),
                                  child: Text(
                                    w.name,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                
                // --- SEARCH BAR OVERLAY ---
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(color: AppColors.shadow.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (val) => _searchPlace(val, autoMove: true),
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'Cari desa, jalan, atau nama bengkel...',
                            hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                            prefixIcon: IconButton(
                              icon: Icon(Icons.search_rounded, color: AppColors.primary),
                              onPressed: () {
                                _searchPlace(_searchCtrl.text, autoMove: true);
                              },
                            ),
                            suffixIcon: _isSearching 
                              ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                              : IconButton(
                                  icon: Icon(Icons.clear_rounded, color: AppColors.textSecondary),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchResults = []);
                                    FocusScope.of(context).unfocus();
                                  },
                                ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                      if (_searchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          constraints: const BoxConstraints(maxHeight: 250),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final item = _searchResults[index];
                              return ListTile(
                                leading: Icon(Icons.location_on_outlined, color: AppColors.textSecondary),
                                title: Text(item['display_name'] ?? 'Lokasi', style: AppTextStyles.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                                onTap: () {
                                  FocusScope.of(context).unfocus();
                                  final lat = double.tryParse(item['lat'].toString()) ?? 0.0;
                                  final lon = double.tryParse(item['lon'].toString()) ?? 0.0;
                                  final pos = LatLng(lat, lon);
                                  setState(() {
                                    _selectedLocation = pos;
                                    _searchResults = [];
                                    _searchCtrl.text = item['name'] ?? '';
                                    _selectedPlaceName = item['name'] ?? item['display_name'];
                                    _selectedPlaceAddress = item['display_name'];
                                    _lastGeocodedLocation = pos;
                                  });
                                  _mapController.move(pos, 16.0);
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                // --- END SEARCH BAR OVERLAY ---

                // Center Pin Marker
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 40.0), // Adjust to make the pin tip exactly at the center
                    child: Icon(
                      Icons.location_on_rounded,
                      color: AppColors.error,
                      size: 48,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 30,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadow.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Geser peta untuk menentukan titik koordinat pasti bengkel.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lat: ${_selectedLocation.latitude.toStringAsFixed(6)}',
                              style: AppTextStyles.labelLarge,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Lng: ${_selectedLocation.longitude.toStringAsFixed(6)}',
                              style: AppTextStyles.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () async {
                              if (_lastGeocodedLocation != _selectedLocation) {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) => const Center(
                                    child: Card(
                                      child: Padding(
                                        padding: EdgeInsets.all(20),
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  ),
                                );
                                await _reverseGeocode(_selectedLocation);
                                if (context.mounted) {
                                  Navigator.pop(context); // Dismiss the loading dialog
                                }
                              }

                              if (mounted) {
                                Navigator.pop(context, {
                                  'location': _selectedLocation,
                                  'name': _selectedPlaceName,
                                  'address': _selectedPlaceAddress,
                                });
                              }
                            },
                            child: Text('Konfirmasi & Simpan Lokasi', style: AppTextStyles.buttonMedium.copyWith(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 180,
                  right: 20,
                  child: FloatingActionButton(
                    heroTag: 'myLocation',
                    backgroundColor: AppColors.surface,
                    onPressed: _getCurrentLocation,
                    child: Icon(Icons.my_location_rounded, color: AppColors.primary),
                  ),
                )
              ],
            ),
    );
  }
}
