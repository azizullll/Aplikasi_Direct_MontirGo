import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../auth/models/user_model.dart';
import '../providers/admin_user_provider.dart';

class AdminAddUserScreen extends StatefulWidget {
  final UserModel? user;
  const AdminAddUserScreen({super.key, this.user});

  @override
  State<AdminAddUserScreen> createState() => _AdminAddUserScreenState();
}

class _AdminAddUserScreenState extends State<AdminAddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _selectedRole = 'user';
  String? _photoPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      final u = widget.user!;
      _nameCtrl.text = u.fullName;
      _emailCtrl.text = u.email;
      _phoneCtrl.text = u.phone;
      _addressCtrl.text = u.address ?? '';
      _selectedRole = u.role;
      _photoPath = u.photoUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (file != null) {
        setState(() {
          _photoPath = file.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking user profile image: $e');
    }
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final isEdit = widget.user != null;

    final userData = UserModel(
      uid: isEdit ? widget.user!.uid : 'user-${DateTime.now().millisecondsSinceEpoch}',
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      photoUrl: _photoPath,
      role: _selectedRole,
      createdAt: isEdit ? widget.user!.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final provider = context.read<AdminUserProvider>();
    bool success;
    if (isEdit) {
      success = await provider.updateUser(
        userData,
        password: _passwordCtrl.text.trim().isEmpty ? null : _passwordCtrl.text.trim(),
      );
    } else {
      success = await provider.addUser(userData, _passwordCtrl.text.trim());
    }

    setState(() => _isSaving = false);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit ? 'Profil pengguna berhasil diperbarui!' : 'Pengguna baru berhasil ditambahkan!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal menyimpan data pengguna.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.primary,
        title: Text(isEdit ? 'Edit Pengguna' : 'Tambah Pengguna Baru', style: AppTextStyles.headingMedium.copyWith(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Data Akun & Profil', isDark),
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.surfaceVariant,
                        backgroundImage: _photoPath != null && _photoPath!.isNotEmpty
                            ? (_photoPath!.startsWith('http')
                                ? NetworkImage(_photoPath!)
                                : FileImage(File(_photoPath!)) as ImageProvider)
                            : null,
                        child: _photoPath == null || _photoPath!.isEmpty
                            ? Icon(Icons.person_rounded, size: 50, color: isDark ? Colors.white54 : AppColors.textSecondary)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.secondary : AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: isDark ? AppColors.primary : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildTextField(
                controller: _nameCtrl,
                label: 'Nama Lengkap (*)',
                hint: 'Contoh: Ahmad Fauzi',
                icon: Icons.person_rounded,
                isDark: isDark,
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama lengkap wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _emailCtrl,
                label: 'Alamat Email (*)',
                hint: 'Contoh: fauzi@example.com',
                icon: Icons.email_rounded,
                readOnly: isEdit,
                isDark: isDark,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Alamat email wajib diisi';
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val.trim())) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _passwordCtrl,
                label: isEdit ? 'Ganti Password (Kosongkan jika tidak diubah)' : 'Password (*)',
                hint: 'Masukkan password...',
                icon: Icons.lock_rounded,
                obscureText: true,
                isDark: isDark,
                validator: (val) {
                  if (!isEdit && (val == null || val.isEmpty)) return 'Password wajib diisi untuk pengguna baru';
                  if (val != null && val.isNotEmpty && val.length < 6) return 'Password minimal 6 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _phoneCtrl,
                label: 'Nomor Telepon (*)',
                hint: 'Contoh: 081234567890',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                isDark: isDark,
                validator: (val) => val == null || val.trim().isEmpty ? 'Nomor telepon wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _addressCtrl,
                label: 'Alamat Tempat Tinggal',
                hint: 'Masukkan alamat...',
                icon: Icons.home_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Hak Akses & Peran', isDark),
              Text('Tentukan peran (role) pengguna di aplikasi.', style: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.transparent),
                  boxShadow: [BoxShadow(color: isDark ? Colors.black26 : AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedRole,
                    isExpanded: true,
                    dropdownColor: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary, fontSize: 16),
                    icon: Icon(Icons.arrow_drop_down_rounded, color: isDark ? AppColors.secondary : AppColors.primary, size: 30),
                    items: [
                      DropdownMenuItem(
                        value: 'user',
                        child: Text('Pengguna Umum (User)', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
                      ),
                      DropdownMenuItem(
                        value: 'admin',
                        child: Text('Administrator (Admin)', style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedRole = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isSaving ? null : _saveUser,
                  child: _isSaving
                      ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: isDark ? AppColors.primary : Colors.white, strokeWidth: 2))
                      : Text('Simpan Data Pengguna', style: AppTextStyles.buttonLarge.copyWith(color: isDark ? AppColors.primary : Colors.white)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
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
    bool readOnly = false,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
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
          child: TextFormField(
            controller: controller,
            readOnly: readOnly,
            obscureText: obscureText,
            keyboardType: keyboardType,
            validator: validator,
            style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white38 : AppColors.textSecondary),
              prefixIcon: icon != null ? Icon(icon, color: isDark ? AppColors.secondary : AppColors.primary, size: 20) : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: icon != null ? 0 : 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
