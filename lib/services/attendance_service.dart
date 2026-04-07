import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode;
import '../models/attendance.dart';
import '../models/class.dart';
import '../models/user.dart';

class AttendanceService {
  static final String baseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api'
      : 'http://localhost:5000/api';

  // Headers cho API requests
  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // 1. Lấy danh sách lớp được gán cho trainer
  // GET /api/trainers/classes
  Future<Map<String, dynamic>> getAssignedClasses(String? token) async {
    try {
      print('\n=== GET ASSIGNED CLASSES ===');
      print('URL: $baseUrl/trainers/classes');

      final response = await http.get(
        Uri.parse('$baseUrl/trainers/classes'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        List<dynamic> classList;
        if (decoded is List) {
          classList = decoded;
        } else if (decoded is Map && decoded['classes'] != null) {
          classList = decoded['classes'];
        } else if (decoded is Map && decoded['data'] != null) {
          classList = decoded['data'];
        } else {
          classList = [];
        }

        final classes = classList.map((e) => GymClass.fromJson(e)).toList();

        return {
          'success': true,
          'classes': classes,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể lấy danh sách lớp',
        };
      }
    } catch (e) {
      print('❌ Error getting assigned classes: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // 2. Lấy lịch học/sessions của lớp
  // GET /api/trainers/class/:classId/full-schedule
  Future<Map<String, dynamic>> getClassFullSchedule(String classId, String? token) async {
    try {
      print('\n=== GET CLASS FULL SCHEDULE ===');
      print('URL: $baseUrl/trainers/class/$classId/full-schedule');

      final response = await http.get(
        Uri.parse('$baseUrl/trainers/class/$classId/full-schedule'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        // Backend trả về format: { success: true, fullSchedule: [...], classInfo: {...} }
        List<dynamic> scheduleList;
        if (decoded is Map && decoded['fullSchedule'] != null) {
          scheduleList = decoded['fullSchedule'];
          print('✅ Loaded ${scheduleList.length} sessions from fullSchedule');
        } else if (decoded is Map && decoded['schedule'] != null) {
          scheduleList = decoded['schedule'];
        } else if (decoded is List) {
          scheduleList = decoded;
        } else if (decoded is Map && decoded['data'] != null) {
          scheduleList = decoded['data'];
        } else {
          scheduleList = [];
        }

        // Debug: Print first session to verify structure
        if (scheduleList.isNotEmpty) {
          print('Sample session data: ${scheduleList[0]}');
        }

        return {
          'success': true,
          'schedule': scheduleList,
          'classInfo': decoded is Map ? decoded['classInfo'] : null,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể lấy lịch học',
        };
      }
    } catch (e) {
      print('❌ Error getting class schedule: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // 3. Lấy danh sách học viên của lớp
  // Sử dụng attendance records để lấy danh sách thành viên (vì trainer không có quyền truy cập endpoint members)
  Future<Map<String, dynamic>> getClassMembers(String classId, String? token) async {
    try {
      print('\n=== GET CLASS MEMBERS (from attendance) ===');
      
      // Lấy từ attendance của buổi đầu tiên
      // Backend đã populate userId với full user info
      final attendanceResult = await _getAttendanceWithUserInfo(classId, token);
      
      if (attendanceResult['success'] == true && attendanceResult['users'] != null) {
        final users = attendanceResult['users'] as List<User>;
        print('Successfully extracted ${users.length} members from attendance');
        
        return {
          'success': true,
          'members': users,
        };
      } else {
        return {
          'success': false,
          'error': 'Không thể lấy danh sách học viên từ attendance records',
        };
      }
    } catch (e) {
      print('❌ Error getting class members: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Helper method to get users from attendance records
  Future<Map<String, dynamic>> _getAttendanceWithUserInfo(String classId, String? token) async {
    try {
      print('Getting attendance with user info...');
      
      // Thử lấy từ nhiều sessions để đảm bảo có đủ members
      Map<String, User> uniqueUsers = {};
      
      for (int session = 1; session <= 5; session++) {
        print('Checking session $session...');
        
        final response = await http.get(
          Uri.parse('$baseUrl/attendance/session/$classId/$session'),
          headers: _headers(token),
        );

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          
          List<dynamic> attendanceList;
          if (decoded is List) {
            attendanceList = decoded;
          } else if (decoded is Map && decoded['attendance'] != null) {
            attendanceList = decoded['attendance'];
          } else if (decoded is Map && decoded['data'] != null) {
            attendanceList = decoded['data'];
          } else {
            continue;
          }

          print('Found ${attendanceList.length} attendance records in session $session');

          // Parse user info từ attendance
          for (var item in attendanceList) {
            if (item is Map && item['userId'] is Map) {
              try {
                final userMap = Map<String, dynamic>.from(item['userId']);
                final userId = userMap['_id'] as String? ?? userMap['id'] as String? ?? '';
                
                if (userId.isNotEmpty && !uniqueUsers.containsKey(userId)) {
                  // Parse user object
                  final user = User.fromJson(userMap);
                  uniqueUsers[userId] = user;
                  print('Added user: ${user.username} (${user.email})');
                }
              } catch (e) {
                print('Error parsing user from attendance: $e');
              }
            }
          }
          
          // Nếu đã có users, không cần check thêm session
          if (uniqueUsers.isNotEmpty) {
            print('Found ${uniqueUsers.length} unique users, stopping search');
            break;
          }
        }
      }

      if (uniqueUsers.isEmpty) {
        return {
          'success': false,
          'error': 'Không tìm thấy học viên nào trong attendance records',
        };
      }

      return {
        'success': true,
        'users': uniqueUsers.values.toList(),
      };
    } catch (e) {
      print('Error in _getAttendanceWithUserInfo: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // DEPRECATED: Old method trying API endpoints
  Future<Map<String, dynamic>> _getMembersFromAPI(String classId, String? token) async {
    try {
      // Thử endpoint dành cho trainer trước
      String url = '$baseUrl/trainers/class/$classId/members';
      print('Trying trainer endpoint: $url');

      var response = await http.get(
        Uri.parse(url),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');

      // Nếu 403 hoặc 404, thử endpoint thông thường
      if (response.statusCode == 403 || response.statusCode == 404) {
        print('Trainer endpoint failed, trying regular endpoint...');
        url = '$baseUrl/classes/$classId/members';
        print('URL: $url');
        
        response = await http.get(
          Uri.parse(url),
          headers: _headers(token),
        );
        
        print('Response status: ${response.statusCode}');
      }

      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        List<dynamic> memberList;
        if (decoded is List) {
          memberList = decoded;
        } else if (decoded is Map && decoded['members'] != null) {
          memberList = decoded['members'];
        } else if (decoded is Map && decoded['data'] != null) {
          memberList = decoded['data'];
        } else {
          memberList = [];
        }

        print('Member list count: ${memberList.length}');

        // Parse users from memberList with error handling
        final members = <User>[];
        for (var e in memberList) {
          try {
            // Nếu là enrollment object với user nested
            if (e is Map && e['user'] != null) {
              final userData = e['user'];
              if (userData is Map) {
                final userMap = Map<String, dynamic>.from(userData);
                print('Parsing user from enrollment: ${userMap['username']}');
                members.add(User.fromJson(userMap));
              }
            }
            // Nếu là user object trực tiếp
            else if (e is Map) {
              final userMap = Map<String, dynamic>.from(e);
              print('Parsing user directly: ${userMap['username']}');
              members.add(User.fromJson(userMap));
            }
          } catch (parseError) {
            print('⚠️ Error parsing user: $parseError');
            print('Problematic data: $e');
            // Tiếp tục với user tiếp theo
          }
        }

        print('Successfully parsed ${members.length} members');

        return {
          'success': true,
          'members': members,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể lấy danh sách học viên',
        };
      }
    } catch (e) {
      print('❌ Error getting class members: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // 4. Lấy danh sách điểm danh của từng buổi
  // GET /api/attendance/session/:classId/:sessionNumber
  Future<Map<String, dynamic>> getSessionAttendance(
    String classId, 
    int sessionNumber, 
    String? token
  ) async {
    try {
      print('\n=== GET SESSION ATTENDANCE ===');
      print('URL: $baseUrl/attendance/session/$classId/$sessionNumber');

      final response = await http.get(
        Uri.parse('$baseUrl/attendance/session/$classId/$sessionNumber'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        List<dynamic> attendanceList;
        if (decoded is List) {
          attendanceList = decoded;
        } else if (decoded is Map && decoded['attendance'] != null) {
          attendanceList = decoded['attendance'];
        } else if (decoded is Map && decoded['data'] != null) {
          attendanceList = decoded['data'];
        } else {
          attendanceList = [];
        }

        final attendances = attendanceList
            .map((e) => Attendance.fromJson(e))
            .toList();

        return {
          'success': true,
          'attendances': attendances,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể lấy dữ liệu điểm danh',
        };
      }
    } catch (e) {
      print('❌ Error getting session attendance: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // 5. Gửi điểm danh
  // POST /api/attendance/mark
  Future<Map<String, dynamic>> markAttendance({
    required String classId,
    required String userId,
    required int sessionNumber,
    required DateTime sessionDate,
    required bool isPresent,
    String notes = '',
    String? token,
  }) async {
    try {
      print('\n=== MARK ATTENDANCE ===');
      print('URL: $baseUrl/attendance/mark');
      print('Class ID: $classId');
      print('User ID: $userId');
      print('Session Number: $sessionNumber');
      print('Is Present: $isPresent');

      final payload = {
        'classId': classId,
        'userId': userId,
        'sessionNumber': sessionNumber,
        'sessionDate': sessionDate.toIso8601String(),
        'isPresent': isPresent,
        'notes': notes,
      };

      print('Payload: $payload');

      final response = await http.post(
        Uri.parse('$baseUrl/attendance/mark'),
        headers: _headers(token),
        body: jsonEncode(payload),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        return {
          'success': true,
          'message': responseData['message'] ?? 'Điểm danh thành công!',
          'attendance': responseData['attendance'] ?? responseData['data'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể điểm danh',
        };
      }
    } catch (e) {
      print('❌ Error marking attendance: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // 6. Lấy tất cả điểm danh của một lớp (optional - để xem tổng quan)
  // GET /api/attendance/class/:classId
  Future<Map<String, dynamic>> getClassAttendances(String classId, String? token) async {
    try {
      print('\n=== GET ALL CLASS ATTENDANCES ===');
      print('URL: $baseUrl/attendance/class/$classId');

      final response = await http.get(
        Uri.parse('$baseUrl/attendance/class/$classId'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        List<dynamic> attendanceList;
        if (decoded is List) {
          attendanceList = decoded;
        } else if (decoded is Map && decoded['attendances'] != null) {
          attendanceList = decoded['attendances'];
        } else if (decoded is Map && decoded['data'] != null) {
          attendanceList = decoded['data'];
        } else {
          attendanceList = [];
        }

        final attendances = attendanceList
            .map((e) => Attendance.fromJson(e))
            .toList();

        return {
          'success': true,
          'attendances': attendances,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể lấy dữ liệu điểm danh',
        };
      }
    } catch (e) {
      print('❌ Error getting class attendances: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // 7. Lấy lịch sử điểm danh của user cho một lớp cụ thể
  // GET /api/attendance/class/:classId/user/:userId
  Future<Map<String, dynamic>> getUserAttendanceHistory({
    required String classId,
    required String userId,
    String? token,
  }) async {
    try {
      print('\n=== GET USER ATTENDANCE HISTORY ===');
      print('URL: $baseUrl/attendance/class/$classId/user/$userId');

      final response = await http.get(
        Uri.parse('$baseUrl/attendance/class/$classId/user/$userId'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        print('Decoded type: ${decoded.runtimeType}');
        print('Decoded keys: ${decoded is Map ? decoded.keys.toList() : "Not a Map"}');
        
        // Xử lý response - có thể trả về nhiều format
        List<dynamic> attendanceList;
        
        if (decoded is List) {
          attendanceList = decoded;
          print('Format: Direct array');
        } else if (decoded is Map && decoded['attendances'] != null) {
          attendanceList = decoded['attendances'];
          print('Format: attendances key');
        } else if (decoded is Map && decoded['attendanceHistory'] != null) {
          attendanceList = decoded['attendanceHistory'];
          print('Format: attendanceHistory key');
        } else if (decoded is Map && decoded['data'] != null) {
          attendanceList = decoded['data'];
          print('Format: data key');
        } else if (decoded is Map && decoded['report'] != null) {
          attendanceList = decoded['report'];
          print('Format: report key');
        } else {
          attendanceList = [];
          print('Format: Unknown, using empty array');
        }

        print('Total attendance records: ${attendanceList.length}');
        
        // Log sample record để debug
        if (attendanceList.isNotEmpty) {
          print('Sample record: ${attendanceList[0]}');
        }

        // Sắp xếp theo sessionNumber tăng dần
        attendanceList.sort((a, b) {
          final sessionA = a['sessionNumber'] ?? 0;
          final sessionB = b['sessionNumber'] ?? 0;
          return sessionA.compareTo(sessionB);
        });

        return {
          'success': true,
          'attendanceHistory': attendanceList,
        };
      } else if (response.statusCode == 404) {
        // User chưa có attendance nào trong lớp này
        print('⚠️  No attendance data found for user in this class');
        return {
          'success': true,
          'attendanceHistory': [],
        };
      } else {
        // Try parse error message
        try {
          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'error': errorData['message'] ?? 'Không thể lấy lịch sử điểm danh',
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'Lỗi server (${response.statusCode})',
          };
        }
      }
    } catch (e) {
      print('❌ Error getting user attendance history: $e');
      return {
        'success': false,
        'error': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }

  // GET /api/attendance/user/:userId/report - Lấy báo cáo điểm danh tổng quan của user
  Future<Map<String, dynamic>> getUserAttendanceReport(String userId, String? token) async {
    try {
      print('\n=== GET USER ATTENDANCE REPORT ===');
      print('URL: $baseUrl/attendance/user/$userId/report');
      print('User ID: $userId');

      final response = await http.get(
        Uri.parse('$baseUrl/attendance/user/$userId/report'),
        headers: _headers(token),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        return {
          'success': true,
          'report': decoded['report'] ?? decoded['data'] ?? decoded,
        };
      } else if (response.statusCode == 404) {
        return {
          'success': true,
          'report': null,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể lấy báo cáo điểm danh',
        };
      }
    } catch (e) {
      print('❌ Error getting user attendance report: $e');
      return {
        'success': false,
        'error': 'Lỗi kết nối: ${e.toString()}',
      };
    }
  }
}
