import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../workshop/models/workshop_model.dart';
import '../../workshop/providers/workshop_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'map_picker_screen.dart';

class AdminAddWorkshopScreen extends StatefulWidget {
  final WorkshopModel? workshop;
  const AdminAddWorkshopScreen({super.key, this.workshop});

  @override
  State<AdminAddWorkshopScreen> createState() => _AdminAddWorkshopScreenState();
}

class _AdminAddWorkshopScreenState extends State<AdminAddWorkshopScreen> {
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ownerCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _photoUrlCtrl = TextEditingController();
  final _openTimeCtrl = TextEditingController(text: '08:00');
  final _closeTimeCtrl = TextEditingController(text: '17:00');

  final List<String> _availableServices = [
    'Ganti Oli',
    'Tambal Ban Tubeless',
    'Servis Injeksi',
    'Tune Up Mesin',
    'Ganti Aki',
    'Overhaul (Turun Mesin)',
    'Cuci Salju',
  ];

  final Set<String> _selectedServices = {};

  bool _isSaving = false;
  bool _isGeocoding = false;
  bool _isMapSelecting = false;
  Timer? _addressDebounce;

  @override
  void initState() {
    super.initState();

    if (widget.workshop != null) {
      final w = widget.workshop!;
      _nameCtrl.text = w.name;
      _addressCtrl.text = w.address;
      _phoneCtrl.text = w.phone;
      _ownerCtrl.text = w.ownerName;
      _descCtrl.text = w.description;
      _latCtrl.text = w.latitude.toString();
      _lngCtrl.text = w.longitude.toString();
      _photoUrlCtrl.text = w.photoUrl ?? '';
      _openTimeCtrl.text = w.openTime;
      _closeTimeCtrl.text = w.closeTime;
      _selectedServices.addAll(w.services);
    }

    _addressCtrl.addListener(_onAddressChanged);
  }

  @override
  void dispose() {
    _addressCtrl.removeListener(_onAddressChanged);
    _addressDebounce?.cancel();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _ownerCtrl.dispose();
    _descCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _photoUrlCtrl.dispose();
    _openTimeCtrl.dispose();
    _closeTimeCtrl.dispose();
    super.dispose();
  }

  void _onAddressChanged() {
    if (_isMapSelecting) return;

    // Immediately clear coordinates when user types a new address
    // so they know the old coordinates are no longer valid for this new input.
    if (_latCtrl.text.isNotEmpty || _lngCtrl.text.isNotEmpty) {
      setState(() {
        _latCtrl.text = '';
        _lngCtrl.text = '';
      });
    }
    if (_addressDebounce?.isActive ?? false) _addressDebounce!.cancel();
    _addressDebounce = Timer(const Duration(milliseconds: 1500), () {
      _geocodeAddress(_addressCtrl.text);
    });
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _photoUrlCtrl.text = image.path;
        });
      }
    } catch (e) {
      debugPrint('Gagal memilih gambar: $e');
    }
  }

  Future<void> _geocodeAddress(String address) async {
    if (address.trim().isEmpty) {
      setState(() {
        _latCtrl.text = '';
        _lngCtrl.text = '';
      });
      return;
    }

    setState(() {
      _isGeocoding = true;
    });

    try {
      // Prioritize Jember (viewbox) and restrict to Indonesia (countrycodes)
      final response = await http.get(Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)}&format=json&limit=1&countrycodes=id&viewbox=113.3,-8.5,114.1,-7.9'
      ), headers: {
        'User-Agent': 'MontirGoAdminApp/1.0 (contact: support@montirgo.com)'
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        if (data.isNotEmpty) {
          final first = data.first;
          final lat = double.tryParse(first['lat'].toString()) ?? 0.0;
          final lon = double.tryParse(first['lon'].toString()) ?? 0.0;
          if (mounted) {
            setState(() {
              _latCtrl.text = lat.toStringAsFixed(6);
              _lngCtrl.text = lon.toStringAsFixed(6);
            });
          }
        } else {
          // Fallback broad search in Indonesia
          final broadResponse = await http.get(Uri.parse(
              'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)}&format=json&limit=1&countrycodes=id'
          ), headers: {
            'User-Agent': 'MontirGoAdminApp/1.0 (contact: support@montirgo.com)'
          });

          if (broadResponse.statusCode == 200) {
            final broadData = json.decode(broadResponse.body) as List;
            if (broadData.isNotEmpty) {
              final first = broadData.first;
              final lat = double.tryParse(first['lat'].toString()) ?? 0.0;
              final lon = double.tryParse(first['lon'].toString()) ?? 0.0;
              if (mounted) {
                setState(() {
                  _latCtrl.text = lat.toStringAsFixed(6);
                  _lngCtrl.text = lon.toStringAsFixed(6);
                });
              }
            } else {
              // Not found warning
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Koordinat untuk alamat "$address" tidak ditemukan otomatis. Anda dapat memasukkannya secara manual.'),
                    backgroundColor: AppColors.warning,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  )
                );
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error geocoding: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isGeocoding = false;
        });
      }
    }
  }

  Future<void> _openMapPicker() async {
    final double? lat = double.tryParse(_latCtrl.text);
    final double? lng = double.tryParse(_lngCtrl.text);
    LatLng? initialLoc;
    if (lat != null && lng != null) {
      initialLoc = LatLng(lat, lng);
    }

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(
          initialLocation: initialLoc,
          editingWorkshopId: widget.workshop?.id,
        ),
      ),
    );

    if (result != null) {
      final LatLng? loc = result['location'] as LatLng?;
      final String? address = result['address'] as String?;
      
      setState(() {
        _isMapSelecting = true;
        if (loc != null) {
          _latCtrl.text = loc.latitude.toStringAsFixed(6);
          _lngCtrl.text = loc.longitude.toStringAsFixed(6);
        }
        if (address != null && address.isNotEmpty) {
          _addressCtrl.text = address;
        }
        _isMapSelecting = false;
      });
    }
  }

  Future<void> _saveWorkshop() async {
    if (_nameCtrl.text.isEmpty || _addressCtrl.text.isEmpty || _latCtrl.text.isEmpty || _lngCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Harap lengkapi nama bengkel, alamat, dan lokasi!'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        )
      );
      return;
    }

    setState(() => _isSaving = true);

    final isEdit = widget.workshop != null;
    final photoUrl = _photoUrlCtrl.text.trim().isEmpty ? null : _photoUrlCtrl.text.trim();

    final workshopData = WorkshopModel(
      id: isEdit ? widget.workshop!.id : '', 
      name: _nameCtrl.text.trim(),
      ownerName: _ownerCtrl.text.trim().isEmpty ? 'Owner' : _ownerCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty ? 'Bengkel Mitra MontirGo' : _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      phone: _phoneCtrl.text.trim().isEmpty ? '08000000000' : _phoneCtrl.text.trim(),
      latitude: double.tryParse(_latCtrl.text) ?? 0.0,
      longitude: double.tryParse(_lngCtrl.text) ?? 0.0,
      photoUrl: photoUrl,
      rating: isEdit ? widget.workshop!.rating : 0.0,
      reviewCount: isEdit ? widget.workshop!.reviewCount : 0,
      isOpen: isEdit ? widget.workshop!.isOpen : true,
      openTime: _openTimeCtrl.text.trim(),
      closeTime: _closeTimeCtrl.text.trim(),
      services: _selectedServices.toList(),
      imageUrls: isEdit ? widget.workshop!.imageUrls : const [],
      createdAt: isEdit ? widget.workshop!.createdAt : DateTime.now(),
    );

    if (isEdit) {
      await context.read<WorkshopProvider>().updateWorkshop(workshopData);
    } else {
      await context.read<WorkshopProvider>().addWorkshop(workshopData);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit ? 'Data bengkel berhasil diperbarui!' : 'Data bengkel berhasil disimpan ke database!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.primary,
        title: Text(widget.workshop != null ? 'Edit Data Bengkel' : 'Tambah Bengkel Baru', style: AppTextStyles.headingMedium.copyWith(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Informasi Dasar', isDark),
            _buildTextField(
              controller: _nameCtrl,
              label: 'Nama Bengkel (*)',
              hint: 'Contoh: Bengkel Maju Jaya',
              icon: Icons.store_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _ownerCtrl,
              label: 'Nama Pemilik',
              hint: 'Contoh: Budi Santoso',
              icon: Icons.person_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _phoneCtrl,
              label: 'Nomor Telepon',
              hint: 'Contoh: 081234567890',
              icon: Icons.phone_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _descCtrl,
              label: 'Deskripsi Singkat',
              hint: 'Tuliskan deskripsi bengkel...',
              icon: Icons.description_rounded,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _photoUrlCtrl,
              label: 'Foto Bengkel (URL atau Galeri)',
              hint: 'Pilih dari galeri atau tempel URL gambar',
              icon: Icons.image_rounded,
              isDark: isDark,
              suffix: IconButton(
                icon: Icon(Icons.photo_library_rounded, color: isDark ? AppColors.secondary : AppColors.primary),
                onPressed: _pickImage,
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('Jam Operasional', isDark),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : AppColors.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.secondary.withOpacity(0.4) : AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTimeField(
                      context: context,
                      controller: _openTimeCtrl,
                      label: 'Jam Buka (*)',
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTimeField(
                      context: context,
                      controller: _closeTimeCtrl,
                      label: 'Jam Tutup (*)',
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            _buildSectionTitle('Alamat & Koordinat', isDark),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : AppColors.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.secondary.withOpacity(0.4) : AppColors.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ketikkan alamat lengkap di bawah. Sistem akan secara otomatis mencari koordinat Latitude dan Longitude untuk kalkulasi jarak rekomendasi montir terdekat.', 
                    style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _addressCtrl,
                    label: 'Alamat Lengkap (*)',
                    hint: 'Contoh: Jl. Mastrip No. 10, Jember',
                    icon: Icons.location_on_rounded,
                    isDark: isDark,
                    suffix: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isGeocoding)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: isDark ? AppColors.secondary : AppColors.primary),
                            ),
                          ),
                        IconButton(
                          icon: Icon(Icons.map_rounded, color: isDark ? AppColors.secondary : AppColors.primary),
                          tooltip: 'Pilih dari Peta',
                          onPressed: _openMapPicker,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _latCtrl,
                          label: 'Latitude (*)',
                          hint: 'Mencari otomatis...',
                          readOnly: false,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _lngCtrl,
                          label: 'Longitude (*)',
                          hint: 'Mencari otomatis...',
                          readOnly: false,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openMapPicker,
                      icon: Icon(Icons.map_rounded, color: isDark ? AppColors.secondary : AppColors.primary),
                      label: Text('Pilih & Konfirmasi Lokasi dari Peta', style: TextStyle(color: isDark ? AppColors.secondary : AppColors.primary)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: isDark ? AppColors.secondary : AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('Pilih Layanan Tersedia', isDark),
            Text('Centang layanan spesifik yang disediakan oleh bengkel ini.', 
              style: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableServices.map((service) {
                final isSelected = _selectedServices.contains(service);
                return FilterChip(
                  label: Text(service),
                  labelStyle: AppTextStyles.captionLarge.copyWith(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : AppColors.textPrimary),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  selected: isSelected,
                  selectedColor: isDark ? AppColors.secondary : AppColors.primary,
                  checkmarkColor: isDark ? AppColors.primary : Colors.white,
                  backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: isSelected ? (isDark ? AppColors.secondary : AppColors.primary) : (isDark ? const Color(0xFF334155) : AppColors.divider)),
                  ),
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        _selectedServices.add(service);
                      } else {
                        _selectedServices.remove(service);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _isSaving ? null : _saveWorkshop,
                child: _isSaving 
                  ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: isDark ? AppColors.primary : Colors.white, strokeWidth: 2))
                  : Text('Simpan Data Bengkel', style: AppTextStyles.buttonLarge.copyWith(color: isDark ? AppColors.primary : Colors.white)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: AppTextStyles.headingSmall.copyWith(color: isDark ? AppColors.secondary : AppColors.primary),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    Widget? suffix,
    bool readOnly = false,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: readOnly 
                ? (isDark ? const Color(0xFF0F172A).withOpacity(0.5) : AppColors.surfaceVariant.withOpacity(0.3)) 
                : (isDark ? const Color(0xFF1E293B) : AppColors.surface),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.transparent),
            boxShadow: readOnly ? [] : [BoxShadow(color: isDark ? Colors.black26 : AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white38 : AppColors.textSecondary),
              prefixIcon: icon != null ? Icon(icon, color: isDark ? AppColors.secondary : AppColors.primary, size: 20) : null,
              suffixIcon: suffix,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: icon != null ? 0 : 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final existing = controller.text.split(':');
            var initialTime = const TimeOfDay(hour: 8, minute: 0);
            if (existing.length >= 2) {
              initialTime = TimeOfDay(
                hour: int.tryParse(existing[0]) ?? 8,
                minute: int.tryParse(existing[1]) ?? 0,
              );
            }
            final picked = await showTimePicker(
              context: context,
              initialTime: initialTime,
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: isDark
                        ? ColorScheme.dark(
                            primary: AppColors.secondary,
                            onPrimary: AppColors.primary,
                            surface: const Color(0xFF1E293B),
                          )
                        : ColorScheme.light(
                            primary: AppColors.primary,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                          ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              final hh = picked.hour.toString().padLeft(2, '0');
              final mm = picked.minute.toString().padLeft(2, '0');
              setState(() {
                controller.text = '$hh:$mm';
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.transparent),
              boxShadow: [BoxShadow(color: isDark ? Colors.black26 : AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                Icon(Icons.access_time_rounded, color: isDark ? AppColors.secondary : AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Text(
                  controller.text,
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
