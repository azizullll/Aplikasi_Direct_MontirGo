import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _rememberMe = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final success = await auth.signIn(_emailCtrl.text, _passwordCtrl.text);
    if (mounted) {
      if (success) {
        if (auth.isAdmin) {
          Navigator.pushReplacementNamed(context, AppRoutes.adminMain);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.main);
        }
      } else {
        _showError(auth.errorMessage ?? 'Login gagal');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _forgotPassword() {
    Navigator.pushNamed(context, AppRoutes.forgotPassword);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Top hero gradient
          _buildHeroHeader(),
          // Scrollable content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 140),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: _buildCard(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      height: 260,
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(right: -40, top: -40,
            child: Container(width: 180, height: 180,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05)))),
          Positioned(left: -30, bottom: -30,
            child: Container(width: 140, height: 140,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.08)))),
          // Logo & title
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 56, 28, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(
                          color: AppColors.secondary.withOpacity(0.3),
                          blurRadius: 20, spreadRadius: 2)],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/images/montirgo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    RichText(
                      text: const TextSpan(children: [
                        TextSpan(text: 'Montir', style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 24,
                          fontWeight: FontWeight.w700, color: Colors.white)),
                        TextSpan(text: 'Go', style: TextStyle(
                          fontFamily: 'Poppins', fontSize: 24,
                          fontWeight: FontWeight.w700, color: AppColors.secondary)),
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Selamat Datang! 👋', style: AppTextStyles.headingXL.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text('Masuk untuk melanjutkan', style: AppTextStyles.bodySmall.copyWith(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 30, offset: const Offset(0, 8)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Login', style: AppTextStyles.headingLarge),
              const SizedBox(height: 4),
              Text('Masukkan kredensial Anda', style: AppTextStyles.bodySmall),
              const SizedBox(height: 28),

              // Email
              AppTextField(
                label: 'Email',
                hint: 'contoh@email.com',
                controller: _emailCtrl,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Email wajib diisi';
                  if (!v.contains('@') || !v.contains('.')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Password
              AppTextField(
                label: 'Password',
                hint: 'Masukkan password',
                controller: _passwordCtrl,
                focusNode: _passwordFocus,
                obscureText: true,
                showPasswordToggle: true,
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                onSubmitted: (_) => _login(),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Password wajib diisi';
                  if (v.length < 6) return 'Password minimal 6 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Remember me & Forgot
              Row(
                children: [
                  Transform.scale(
                    scale: 0.85,
                    child: Switch(
                      value: _rememberMe,
                      onChanged: (v) => setState(() => _rememberMe = v),
                      activeColor: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text('Ingat Saya', style: AppTextStyles.bodySmall),
                  const Spacer(),
                  TextButton(
                    onPressed: _forgotPassword,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: Size.zero,
                    ),
                    child: Text('Lupa Password?',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Login button
              Consumer<AuthProvider>(
                builder: (_, auth, __) => AppButton(
                  label: 'Masuk',
                  isLoading: auth.isLoading,
                  onPressed: _login,
                ),
              ),
              const SizedBox(height: 24),

              // Divider
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Belum punya akun?', style: AppTextStyles.captionLarge),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 16),

              // Register button
              AppButton(
                label: 'Daftar Sekarang',
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
