import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static bool _isDarkMode = false;

  static void setDarkMode(bool value) {
    _isDarkMode = value;
  }

  static bool get isDarkMode => _isDarkMode;

  // Primary — Prestige Navy Blue (Dynamic in dark mode to light blue for readability)
  static Color get primary => _isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF0B2545);
  static Color get primaryLight => _isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFF1A3A6B);
  static Color get primaryDark => _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFF061529);

  // Secondary — Electric Amber (Vibrant, high contrast, stays const)
  static const Color secondary = Color(0xFFFFB000);
  static const Color secondaryLight = Color(0xFFFFCA4D);
  static const Color secondaryDark = Color(0xFFCC8C00);

  // Accent — Emerald Green (Stays const)
  static const Color accent = Color(0xFF2E7D32);
  static const Color accentLight = Color(0xFF43A047);
  static const Color accentDark = Color(0xFF1B5E20);

  // Background & Surface (Slate-based theme for dark mode)
  static Color get background => _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA);
  static Color get surface => _isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  static Color get surfaceVariant => _isDarkMode ? const Color(0xFF334155) : const Color(0xFFEEF2F7);

  // Text (Adapted for slate theme contrast)
  static Color get textPrimary => _isDarkMode ? const Color(0xFFF8FAFC) : const Color(0xFF0B2545);
  static Color get textSecondary => _isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF5A7184);
  static Color get textHint => _isDarkMode ? const Color(0xFF64748B) : const Color(0xFFADB5BD);
  static Color get textOnPrimary => _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFFFFFFF);
  static Color get textOnSecondary => const Color(0xFF0B2545);

  // Status
  static const Color error = Color(0xFFD32F2F);
  static Color get errorLight => _isDarkMode ? const Color(0xFF450A0A) : const Color(0xFFFFEBEE);
  static const Color success = Color(0xFF2E7D32);
  static Color get successLight => _isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFFB000);
  static Color get warningLight => _isDarkMode ? const Color(0xFF78350F) : const Color(0xFFFFF8E1);
  static const Color info = Color(0xFF1565C0);
  static Color get infoLight => _isDarkMode ? const Color(0xFF1E3A8A) : const Color(0xFFE3F2FD);

  // Neutral
  static Color get divider => _isDarkMode ? const Color(0xFF334155) : const Color(0xFFE5E9EF);
  static Color get border => _isDarkMode ? const Color(0xFF475569) : const Color(0xFFD0D8E4);
  static Color get shadow => _isDarkMode ? const Color(0x66000000) : const Color(0x1A0B2545);

  // Gradient presets
  static LinearGradient get primaryGradient => _isDarkMode
      ? const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      : const LinearGradient(
          colors: [Color(0xFF0B2545), Color(0xFF1A3A6B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

  static LinearGradient get amberGradient => const LinearGradient(
        colors: [Color(0xFFFFB000), Color(0xFFFFCA4D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get heroGradient => _isDarkMode
      ? const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
      : const LinearGradient(
          colors: [Color(0xFF0B2545), Color(0xFF0D3267), Color(0xFF1A4A8A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );

  static LinearGradient get cardOverlayGradient => _isDarkMode
      ? const LinearGradient(
          colors: [Colors.transparent, Color(0xCC0F172A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
      : const LinearGradient(
          colors: [Colors.transparent, Color(0xCC0B2545)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
}
