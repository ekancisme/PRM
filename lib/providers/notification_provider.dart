import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../repositories/database_repository.dart';

class NotificationProvider with ChangeNotifier {
  final DatabaseRepository _db = databaseRepositoryInstance;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> fetchNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _db.getNotifications(userId);
    } catch (_) {
      // Handle silently for simple UI alerts
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notifId) async {
    try {
      await _db.markNotificationAsRead(notifId);
      final index = _notifications.indexWhere((n) => n.id == notifId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (_) {}
  }
}
