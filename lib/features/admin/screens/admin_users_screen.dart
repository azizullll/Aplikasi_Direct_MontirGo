import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../auth/models/user_model.dart';
import '../providers/admin_user_provider.dart';
import 'admin_add_user_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminUserProvider>().loadAllUsers();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Consumer<AdminUserProvider>(
        builder: (context, provider, child) {
          final users = provider.users;
          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              _buildSliverAppBar(),
              SliverToBoxAdapter(child: _buildSearchBar(context, provider, isDark)),
              if (provider.isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(child: CircularProgressIndicator(color: isDark ? AppColors.secondary : AppColors.primary)),
                  ),
                )
              else if (users.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'Belum ada data pengguna.',
                        style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(top: 16, bottom: 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildUserCard(context, users[index], provider, isDark),
                      childCount: users.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AdminAddUserScreen()),
            );
          },
          backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
          child: Icon(Icons.add, color: isDark ? AppColors.primary : Colors.white),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manajemen Pengguna', style: AppTextStyles.headingLarge.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Kelola data dan hak akses pengguna', style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, AdminUserProvider provider, bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(isDark ? 0.2 : 0.1), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (val) {
          provider.searchUsers(val);
        },
        style: AppTextStyles.bodyMedium.copyWith(color: isDark ? Colors.white : AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Cari nama, email...',
          hintStyle: AppTextStyles.bodySmall.copyWith(color: isDark ? Colors.white54 : AppColors.textHint),
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 22),
          suffixIcon: IconButton(
            icon: Icon(Icons.clear, color: AppColors.textSecondary, size: 20),
            onPressed: () {
              _searchCtrl.clear();
              provider.searchUsers('');
            },
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel user, AdminUserProvider provider, bool isDark) {
    final isAdmin = user.role == 'admin';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadow.withOpacity(isDark ? 0.1 : 0.05), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: isDark ? const Color(0xFF0F172A) : AppColors.primaryLight,
            backgroundImage: user.photoUrl != null && user.photoUrl!.isNotEmpty
                ? (user.photoUrl!.startsWith('http')
                    ? NetworkImage(user.photoUrl!)
                    : FileImage(File(user.photoUrl!)) as ImageProvider)
                : null,
            child: user.photoUrl == null || user.photoUrl!.isEmpty
                ? Text(
                    user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                    style: AppTextStyles.headingSmall.copyWith(color: Colors.white),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: AppTextStyles.bodyLarge.copyWith(color: isDark ? Colors.white : AppColors.textPrimary),
                ),
                Text(
                  user.email,
                  style: AppTextStyles.captionLarge.copyWith(color: isDark ? Colors.white70 : AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isAdmin ? AppColors.accent.withOpacity(0.15) : AppColors.success.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isAdmin ? 'Admin' : 'Pengguna', 
                    style: AppTextStyles.captionSmall.copyWith(
                      color: isAdmin ? (isDark ? Colors.greenAccent : AppColors.accent) : (isDark ? Colors.greenAccent : AppColors.success),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_outlined, color: isDark ? AppColors.secondary : AppColors.primary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AdminAddUserScreen(user: user)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Hapus Pengguna?'),
                  content: Text('Apakah Anda yakin ingin menghapus akun ${user.fullName}? Data tidak dapat dikembalikan.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: AppColors.error))),
                  ],
                ),
              );
              if (confirm == true) {
                final success = await provider.deleteUser(user.uid);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengguna berhasil dihapus')));
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
