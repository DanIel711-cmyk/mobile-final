import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final ApiService _apiService;

  List<NotificationModel> _notifications = [];
  List<NotificationModel> _unreadNotifications = [];
  bool _isLoading = false;
  String? _error;

  NotificationProvider({required ApiService apiService}) : _apiService = apiService;

  List<NotificationModel> get notifications => _notifications;
  List<NotificationModel> get unreadNotifications => _unreadNotifications;
  int get unreadCount => _unreadNotifications.length;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNotifications() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getNotifications();
      _notifications = response.map((json) => NotificationModel.fromJson(json)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUnreadNotifications() async {
    try {
      final response = await _apiService.getUnreadNotifications();
      _unreadNotifications = response.map((json) => NotificationModel.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _apiService.markNotificationAsRead(id);
      
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = NotificationModel(
          id: _notifications[index].id,
          parentId: _notifications[index].parentId,
          title: _notifications[index].title,
          message: _notifications[index].message,
          type: _notifications[index].type,
          isRead: true,
          readAt: DateTime.now(),
          sentBy: _notifications[index].sentBy,
          createdAt: _notifications[index].createdAt,
          sender: _notifications[index].sender,
        );
      }

      _unreadNotifications.removeWhere((n) => n.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiService.markAllNotificationsAsRead();
      
      _notifications = _notifications.map((n) => NotificationModel(
        id: n.id,
        parentId: n.parentId,
        title: n.title,
        message: n.message,
        type: n.type,
        isRead: true,
        readAt: DateTime.now(),
        sentBy: n.sentBy,
        createdAt: n.createdAt,
        sender: n.sender,
      )).toList();

      _unreadNotifications.clear();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
