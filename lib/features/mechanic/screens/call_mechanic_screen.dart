import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/mechanic_provider.dart';
import '../../auth/providers/auth_provider.dart';
import 'tracking_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

class CallMechanicScreen extends StatefulWidget {
  final String? workshopId;
  const CallMechanicScreen({super.key, this.workshopId});

  @override
  State<CallMechanicScreen> createState() => _CallMechanicScreenState();
}

class _CallMechanicScreenState extends State<CallMechanicScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _complaintCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  String _vehicleType = 'Mobil';
  String _vehicleBrand = '';
  Position? _currentPosition;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _prefillUserData();
    _getCurrentLocation();
  }

  void _prefillUserData() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameCtrl.text = user.fullName;
      _phoneCtrl.text = user.phone;
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationCtrl.text = 'Layanan lokasi tidak aktif';
        setState(() => _isLoadingLocation = false);
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        _locationCtrl.text = 'Izin lokasi ditolak';
        setState(() => _isLoadingLocation = false);
        return;
      }
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _locationCtrl.text =
          'Lat: ${_currentPosition!.latitude.toStringAsFixed(5)}, '
          'Lng: ${_currentPosition!.longitude.toStringAsFixed(5)}';
    } catch (e) {
      _locationCtrl.text = 'Gagal mendapatkan lokasi';
    }
    setState(() => _isLoadingLocation = false);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Lokasi diperlukan. Aktifkan GPS.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }
    FocusScope.of(context).unfocus();
    final uid = context.read<AuthProvider>().currentUser!.uid;
    final provider = context.read<MechanicProvider>();
    final success = await provider.submitRequest(
      userId: uid,
      customerName: _nameCtrl.text,
      customerPhone: _phoneCtrl.text,
      vehicleType: _vehicleType,
      vehicleBrand: _vehicleBrand,
      plateNumber: _plateCtrl.text,
      complaint: _complaintCtrl.text,
      location: _currentPosition!,
      locationAddress: _locationCtrl.text,
      additionalNote: _noteCtrl.text.isEmpty ? null : _noteCtrl.text,
    );
    if (mounted) {
      if (success && provider.activeRequest != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TrackingScreen(requestId: provider.activeRequest!.id)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal mengirim permintaan'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _plateCtrl.dispose();
    _complaintCtrl.dispose(); _noteCtrl.dispose(); _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Panggil Montir'),
        backgroundColor: AppColors.primary,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('👤', 'Data Pelanggan'),
              const SizedBox(height: 12),
              _buildCard(children: [
                AppTextField(
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  controller: _nameCtrl,
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                  validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Nomor HP',
                  hint: '08xxxxxxxxxx',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                  validator: (v) => v == null || v.length < 10 ? 'Nomor HP tidak valid' : null,
                ),
              ]),
              const SizedBox(height: 20),

              _buildSectionHeader('🚗', 'Informasi Kendaraan'),
              const SizedBox(height: 12),
              _buildCard(children: [
                // Vehicle Type dropdown
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jenis Kendaraan', style: AppTextStyles.labelLarge),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _vehicleType,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          items: AppConstants.vehicleTypes.map((t) =>
                            DropdownMenuItem(value: t, child: Text(t, style: AppTextStyles.bodyMedium))).toList(),
                          onChanged: (v) => setState(() => _vehicleType = v!),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Brand
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Merek Kendaraan', style: AppTextStyles.labelLarge),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: InputDecoration(
                        hintText: 'Contoh: Toyota, Honda, Yamaha',
                        prefixIcon: const Icon(Icons.directions_car_outlined, size: 20),
                        hintStyle: AppTextStyles.bodySmall,
                      ),
                      style: AppTextStyles.bodyMedium,
                      onChanged: (v) => _vehicleBrand = v,
                      validator: (v) => v == null || v.isEmpty ? 'Merek kendaraan wajib diisi' : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Nomor Polisi',
                  hint: 'Contoh: B 1234 ABC',
                  controller: _plateCtrl,
                  prefixIcon: const Icon(Icons.tag_rounded, size: 20),
                  validator: (v) => v == null || v.isEmpty ? 'Nomor polisi wajib diisi' : null,
                ),
              ]),
              const SizedBox(height: 20),

              _buildSectionHeader('🔧', 'Detail Keluhan'),
              const SizedBox(height: 12),
              _buildCard(children: [
                AppTextField(
                  label: 'Keluhan Kendaraan',
                  hint: 'Jelaskan masalah yang terjadi...',
                  controller: _complaintCtrl,
                  maxLines: 3,
                  prefixIcon: const Icon(Icons.report_problem_outlined, size: 20),
                  validator: (v) => v == null || v.isEmpty ? 'Keluhan wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Catatan Tambahan (Opsional)',
                  hint: 'Informasi lain yang perlu diketahui montir...',
                  controller: _noteCtrl,
                  maxLines: 2,
                  prefixIcon: const Icon(Icons.notes_rounded, size: 20),
                ),
              ]),
              const SizedBox(height: 20),

              _buildSectionHeader('📍', 'Lokasi Saat Ini'),
              const SizedBox(height: 12),
              _buildCard(children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Koordinat Lokasi', style: AppTextStyles.labelLarge),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(children: [
                              Icon(Icons.location_on_rounded, color: AppColors.primary, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _isLoadingLocation
                                    ? SizedBox(
                                        height: 16,
                                        child: LinearProgressIndicator(
                                          backgroundColor: AppColors.divider,
                                          color: AppColors.secondary))
                                    : Text(_locationCtrl.text.isNotEmpty
                                        ? _locationCtrl.text : 'Mendeteksi lokasi...',
                                      style: AppTextStyles.captionLarge),
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      onPressed: _getCurrentLocation,
                      icon: const Icon(Icons.my_location_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48),
                      ),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 32),

              // Submit button
              Consumer<MechanicProvider>(
                builder: (_, mp, __) => AppButton(
                  label: 'Kirim Permintaan',
                  isLoading: mp.isSubmitting,
                  variant: AppButtonVariant.secondary,
                  prefixIcon: Icon(Icons.send_rounded, size: 18, color: AppColors.primary),
                  onPressed: _submit,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Montir akan segera merespons permintaan Anda',
                  style: AppTextStyles.captionLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String emoji, String title) {
    return Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(width: 8),
      Text(title, style: AppTextStyles.headingSmall),
    ]);
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
