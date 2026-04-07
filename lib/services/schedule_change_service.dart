import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode;
import '../models/schedule_change_request.dart';

class ScheduleChangeService {
  static final String baseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api'
      : 'http://localhost:5000/api';

  // Headers cho API requests
  static Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Lấy danh sách schedule change requests của trainer
  // GET /api/trainers/schedule-change-requests
  static Future<List<ScheduleChangeRequest>> getTrainerScheduleChanges({
    String? token,
    String? status, // 'approved', 'pending', 'rejected', hoặc null để lấy tất cả
  }) async {
    try {
      print('\n=== GET TRAINER SCHEDULE CHANGES ===');
      
      // Build URL với query parameters
      String url = '$baseUrl/trainers/schedule-change-requests';
      if (status != null && status.isNotEmpty) {
        url += '?status=$status';
      }
      
      print('URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        List<dynamic> changeList;
        if (decoded is List) {
          changeList = decoded;
        } else if (decoded is Map && decoded['requests'] != null) {
          // Backend trả về {success: true, requests: [...]}
          changeList = decoded['requests'];
        } else if (decoded is Map && decoded['data'] != null) {
          changeList = decoded['data'];
        } else if (decoded is Map && decoded['scheduleChanges'] != null) {
          changeList = decoded['scheduleChanges'];
        } else {
          changeList = [];
        }

        print('Found ${changeList.length} schedule change requests');

        return changeList
            .map((e) => ScheduleChangeRequest.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        print('❌ Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Error getting trainer schedule changes: $e');
      return [];
    }
  }

  // Lấy danh sách lịch bù đã được duyệt (approved với makeupSchedule)
  static Future<List<ScheduleChangeRequest>> getApprovedMakeupSchedules({
    String? token,
  }) async {
    try {
      final allChanges = await getTrainerScheduleChanges(
        token: token,
        status: 'approved',
      );

      // Lọc chỉ lấy những request có makeupSchedule
      return allChanges.where((change) => change.makeupSchedule != null).toList();
    } catch (e) {
      print('❌ Error getting approved makeup schedules: $e');
      return [];
    }
  }

  // Lấy danh sách các buổi học bị hủy (originalDate từ approved requests)
  static Future<Map<String, List<DateTime>>> getCancelledOriginalDates({
    String? token,
  }) async {
    try {
      final approvedChanges = await getApprovedMakeupSchedules(token: token);
      
      // Tổ chức theo classId -> List<originalDate>
      Map<String, List<DateTime>> cancelledDates = {};
      
      for (var change in approvedChanges) {
        if (!cancelledDates.containsKey(change.classId)) {
          cancelledDates[change.classId] = [];
        }
        cancelledDates[change.classId]!.add(change.originalDate);
      }

      print('Found ${approvedChanges.length} cancelled original dates');
      return cancelledDates;
    } catch (e) {
      print('❌ Error getting cancelled original dates: $e');
      return {};
    }
  }

  // Lấy lịch bù cho các lớp cụ thể (dùng cho user)
  // GET /api/classes/schedule-changes
  static Future<List<ScheduleChangeRequest>> getApprovedMakeupSchedulesForClasses({
    String? token,
    required List<String> classIds,
  }) async {
    try {
      print('\n=== GET MAKEUP SCHEDULES FOR USER CLASSES ===');
      print('Class IDs: ${classIds.join(", ")}');
      
      // Thử endpoint mới trước
      String url = '$baseUrl/classes/schedule-changes';
      print('Trying new endpoint: $url');

      var response = await http.get(
        Uri.parse(url),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');

      // Nếu endpoint mới không hoạt động, fallback về endpoint cũ
      if (response.statusCode == 404) {
        print('⚠️  New endpoint not available, trying old endpoint...');
        url = '$baseUrl/users/schedule-change-requests';
        print('Fallback URL: $url');
        
        response = await http.get(
          Uri.parse(url),
          headers: _headers(token),
        );
        
        print('Fallback response status: ${response.statusCode}');
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        print('Response body sample: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
        
        List<dynamic> changeList;
        if (decoded is List) {
          changeList = decoded;
        } else if (decoded is Map && decoded['requests'] != null) {
          changeList = decoded['requests'];
        } else if (decoded is Map && decoded['data'] != null) {
          changeList = decoded['data'];
        } else if (decoded is Map && decoded['scheduleChanges'] != null) {
          changeList = decoded['scheduleChanges'];
        } else if (decoded is Map && decoded['changes'] != null) {
          changeList = decoded['changes'];
        } else {
          changeList = [];
        }

        print('Found ${changeList.length} schedule change requests for user');

        // Parse và filter chỉ lấy những request có makeupSchedule
        final allChanges = changeList
            .map((e) => ScheduleChangeRequest.fromJson(Map<String, dynamic>.from(e)))
            .where((change) => change.makeupSchedule != null)
            .toList();

        print('Found ${allChanges.length} makeup schedules for user');
        return allChanges;
      } else {
        print('❌ Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Error getting makeup schedules for user: $e');
      return [];
    }
  }

  // Lấy cancelled dates cho các lớp cụ thể (dùng cho user)
  static Future<Map<String, List<DateTime>>> getCancelledOriginalDatesForClasses({
    String? token,
    required List<String> classIds,
  }) async {
    try {
      final approvedChanges = await getApprovedMakeupSchedulesForClasses(
        token: token,
        classIds: classIds,
      );
      
      // Tổ chức theo classId -> List<originalDate>
      Map<String, List<DateTime>> cancelledDates = {};
      
      for (var change in approvedChanges) {
        if (!cancelledDates.containsKey(change.classId)) {
          cancelledDates[change.classId] = [];
        }
        cancelledDates[change.classId]!.add(change.originalDate);
      }

      print('Found ${approvedChanges.length} cancelled dates for user classes');
      return cancelledDates;
    } catch (e) {
      print('❌ Error getting cancelled dates for classes: $e');
      return {};
    }
  }
}
