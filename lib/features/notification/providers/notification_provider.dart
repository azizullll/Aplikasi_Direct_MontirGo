import 'package:flutter/material.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  // Mock notifications
  static final List<NotificationModel> _mockNotifications = [
    NotificationModel(
      id: 'n1', userId: '', type: 'request', isRead: false,
      title: 'Permintaan Montir Diterima!',
      body: 'Pak Hendra dari Bengkel Auto Prima telah menerima permintaan servis Anda. ETA 15 menit.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    NotificationModel(
      id: 'n2', userId: '', type: 'status', isRead: false,
      title: 'Montir Dalam Perjalanan 🏍️',
      body: 'Montir Anda sedang menuju lokasi. Harap siapkan kendaraan.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
    ),
    NotificationModel(
      id: 'n3', userId: '', type: 'promo', isRead: true,
      title: 'Promo Ganti Oli 50% OFF! 🎉',
      body: 'Dapatkan diskon 50% untuk ganti oli di semua bengkel partner MontirGo. Berlaku s.d 30 Juni.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    NotificationModel(
      id: 'n4', userId: '', type: 'info', isRead: true,
      title: 'Servis Selesai ✅',
      body: 'Kendaraan Toyota Anda telah selesai diservis oleh Bengkel Auto Prima. Total biaya: Rp 350.000.',
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    NotificationModel(
      id: 'n5', userId: '', type: 'promo', isRead: true,
      title: 'Bengkel Baru Tersedia! 🔧',
      body: 'Bengkel Super Speed kini tersedia di area Anda. Buka 24 jam!',
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
    ),
  ];

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    _notifications = List.from(_mockNotifications);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final n = _notifications.firstWhere((n) => n.id == id, orElse: () => _notifications.first);
    n.isRead = true;
    notifyListeners();
  }

  Future<void> markAllAsRead(String userId) async {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }
}
