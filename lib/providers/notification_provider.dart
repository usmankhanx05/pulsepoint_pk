import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/notification_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  RealtimeChannel? _channel;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> load(String userId) async {
    try {
      _notifications = await DB.getNotifications(userId);
      notifyListeners();
    } catch (_) {}
    _channel?.unsubscribe();
    _channel = DB.notificationsChannel(userId, (row) {
      final n = AppNotification.fromMap(row);
      if (!_notifications.any((x) => x.id == n.id)) {
        _notifications.insert(0, n);
        notifyListeners();
      }
    })
      ..subscribe();
  }

  Future<void> markRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
    await DB.markNotificationRead(id);
  }

  Future<void> markAllRead() async {
    for (final n in _notifications.where((n) => !n.isRead).toList()) {
      n.isRead = true;
      await DB.markNotificationRead(n.id);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}
