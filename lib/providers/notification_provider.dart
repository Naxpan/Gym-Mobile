import 'dart:async';
import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  int _total = 0;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _errorMessage;
  Timer? _pollingTimer;

  // Getters
  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  int get total => _total;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  // Fetch notifications
  Future<void> fetchNotifications({
    required String? token,
    int page = 1,
    int limit = 20,
    bool append = false,
  }) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    if (!append) {
      _notifications = [];
    }
    notifyListeners();

    try {
      final result = await _notificationService.getNotifications(
        token: token,
        page: page,
        limit: limit,
      );

      if (result['success'] == true) {
        final List<NotificationModel> newNotifications = result['notifications'] ?? [];
        
        if (append) {
          _notifications.addAll(newNotifications);
        } else {
          _notifications = newNotifications;
        }

        _unreadCount = result['unreadCount'] ?? 0;
        _total = result['total'] ?? 0;
        _currentPage = result['page'] ?? page;
        _totalPages = result['totalPages'] ?? 1;
        _hasMore = _currentPage < _totalPages;
        
        print('✅ Fetched ${newNotifications.length} notifications');
        print('Unread count: $_unreadCount');
        print('Current page: $_currentPage/$_totalPages');
      } else {
        _errorMessage = result['error'] ?? 'Không thể tải thông báo';
        print('❌ Error: $_errorMessage');
      }
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
      print('❌ Exception: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load more notifications (pagination)
  Future<void> loadMore({required String? token, int limit = 20}) async {
    if (!_hasMore || _isLoading) return;
    
    await fetchNotifications(
      token: token,
      page: _currentPage + 1,
      limit: limit,
      append: true,
    );
  }

  // Refresh (pull to refresh)
  Future<void> refresh({required String? token, int limit = 20}) async {
    _currentPage = 1;
    _hasMore = true;
    await fetchNotifications(token: token, page: 1, limit: limit);
  }

  // Fetch unread count only
  Future<void> fetchUnreadCount({required String? token}) async {
    try {
      final result = await _notificationService.getUnreadCount(token: token);

      if (result['success'] == true) {
        _unreadCount = result['unreadCount'] ?? 0;
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error fetching unread count: $e');
    }
  }

  // Mark as read
  Future<bool> markAsRead({
    required String? token,
    required String notificationId,
  }) async {
    try {
      final result = await _notificationService.markAsRead(
        token: token,
        notificationId: notificationId,
      );

      if (result['success'] == true) {
        // Update local state
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(
            isRead: true,
            readAt: DateTime.now(),
          );
          if (_unreadCount > 0) {
            _unreadCount--;
          }
          notifyListeners();
        }
        return true;
      } else {
        _errorMessage = result['error'];
        return false;
      }
    } catch (e) {
      _errorMessage = 'Lỗi: $e';
      print('❌ Error marking as read: $e');
      return false;
    }
  }

  // Mark all as read
  Future<bool> markAllAsRead({required String? token}) async {
    try {
      final result = await _notificationService.markAllAsRead(token: token);

      if (result['success'] == true) {
        // Update all notifications to read
        _notifications = _notifications.map((n) {
          return n.copyWith(isRead: true, readAt: DateTime.now());
        }).toList();
        _unreadCount = 0;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'];
        return false;
      }
    } catch (e) {
      _errorMessage = 'Lỗi: $e';
      print('❌ Error marking all as read: $e');
      return false;
    }
  }

  // Delete notification
  Future<bool> deleteNotification({
    required String? token,
    required String notificationId,
  }) async {
    try {
      final result = await _notificationService.deleteNotification(
        token: token,
        notificationId: notificationId,
      );

      if (result['success'] == true) {
        // Remove from local state
        _notifications.removeWhere((n) => n.id == notificationId);
        _total--;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['error'];
        return false;
      }
    } catch (e) {
      _errorMessage = 'Lỗi: $e';
      print('❌ Error deleting notification: $e');
      return false;
    }
  }

  // Start polling (auto-refresh every X seconds)
  void startPolling({required String? token, int intervalSeconds = 30}) {
    stopPolling(); // Stop existing timer if any
    
    _pollingTimer = Timer.periodic(
      Duration(seconds: intervalSeconds),
      (_) => fetchUnreadCount(token: token),
    );
    
    print('🔄 Started polling every $intervalSeconds seconds');
  }

  // Stop polling
  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    print('⏹️ Stopped polling');
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  // Clear all data
  void clear() {
    _notifications = [];
    _unreadCount = 0;
    _total = 0;
    _currentPage = 1;
    _totalPages = 1;
    _hasMore = true;
    _errorMessage = null;
    stopPolling();
    notifyListeners();
  }
}
