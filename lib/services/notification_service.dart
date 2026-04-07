import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode;
import '../models/notification.dart';

class NotificationService {
  static final String baseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api/notifications'
      : 'http://localhost:5000/api/notifications';

  // Headers cho API requests
  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Lấy danh sách notifications
  Future<Map<String, dynamic>> getNotifications({
    required String? token,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      print('\n=== GET NOTIFICATIONS ===');
      print('URL: $baseUrl?page=$page&limit=$limit');
      
      final response = await http.get(
        Uri.parse('$baseUrl?page=$page&limit=$limit'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Parse notifications list
        List<NotificationModel> notifications = [];
        if (data['notifications'] != null && data['notifications'] is List) {
          notifications = (data['notifications'] as List)
              .map((json) => NotificationModel.fromJson(Map<String, dynamic>.from(json)))
              .toList();
        }

        return {
          'success': true,
          'notifications': notifications,
          'total': data['total'] ?? notifications.length,
          'unreadCount': data['unreadCount'] ?? 0,
          'page': data['page'] ?? page,
          'totalPages': data['totalPages'] ?? 1,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể tải thông báo',
        };
      }
    } catch (e) {
      print('❌ Error getting notifications: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Lấy số thông báo chưa đọc
  Future<Map<String, dynamic>> getUnreadCount({required String? token}) async {
    try {
      print('\n=== GET UNREAD COUNT ===');
      print('URL: $baseUrl/unread-count');
      
      final response = await http.get(
        Uri.parse('$baseUrl/unread-count'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'unreadCount': data['unreadCount'] ?? 0,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể tải số thông báo chưa đọc',
        };
      }
    } catch (e) {
      print('❌ Error getting unread count: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Đánh dấu thông báo đã đọc
  Future<Map<String, dynamic>> markAsRead({
    required String? token,
    required String notificationId,
  }) async {
    try {
      print('\n=== MARK AS READ ===');
      print('URL: $baseUrl/$notificationId/read');
      
      final response = await http.patch(
        Uri.parse('$baseUrl/$notificationId/read'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Đã đánh dấu thông báo là đã đọc',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể đánh dấu đã đọc',
        };
      }
    } catch (e) {
      print('❌ Error marking as read: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Đánh dấu TẤT CẢ thông báo đã đọc
  Future<Map<String, dynamic>> markAllAsRead({required String? token}) async {
    try {
      print('\n=== MARK ALL AS READ ===');
      print('URL: $baseUrl/read-all');
      
      final response = await http.patch(
        Uri.parse('$baseUrl/read-all'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Đã đánh dấu tất cả thông báo là đã đọc',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể đánh dấu tất cả đã đọc',
        };
      }
    } catch (e) {
      print('❌ Error marking all as read: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Xóa thông báo (nếu backend có hỗ trợ)
  Future<Map<String, dynamic>> deleteNotification({
    required String? token,
    required String notificationId,
  }) async {
    try {
      print('\n=== DELETE NOTIFICATION ===');
      print('URL: $baseUrl/$notificationId');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/$notificationId'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Đã xóa thông báo',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể xóa thông báo',
        };
      }
    } catch (e) {
      print('❌ Error deleting notification: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}
