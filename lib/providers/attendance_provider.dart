import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../models/class.dart';
import '../models/user.dart';
import '../services/attendance_service.dart';

class AttendanceProvider with ChangeNotifier {
  final AttendanceService _attendanceService = AttendanceService();

  bool _loading = false;
  String? _error;

  // Assigned classes for trainer
  List<GymClass> _assignedClasses = [];
  
  // Full schedule for a specific class
  List<dynamic> _classSchedule = [];
  
  // Members of a specific class
  List<User> _classMembers = [];
  
  // Attendance records for a specific session
  List<Attendance> _sessionAttendances = [];
  
  // All attendance records for a class
  List<Attendance> _classAttendances = [];

  // Getters
  bool get loading => _loading;
  String? get error => _error;
  List<GymClass> get assignedClasses => _assignedClasses;
  List<dynamic> get classSchedule => _classSchedule;
  List<User> get classMembers => _classMembers;
  List<Attendance> get sessionAttendances => _sessionAttendances;
  List<Attendance> get classAttendances => _classAttendances;

  // 1. Load assigned classes for trainer
  Future<void> loadAssignedClasses(String? token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _attendanceService.getAssignedClasses(token);
      
      if (result['success'] == true) {
        _assignedClasses = result['classes'] ?? [];
        _error = null;
      } else {
        _error = result['error'] ?? 'Không thể tải danh sách lớp';
        _assignedClasses = [];
      }
    } catch (e) {
      _error = 'Lỗi: $e';
      _assignedClasses = [];
    }

    _loading = false;
    notifyListeners();
  }

  // 2. Load full schedule for a class
  Future<void> loadClassSchedule(String classId, String? token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _attendanceService.getClassFullSchedule(classId, token);
      
      if (result['success'] == true) {
        _classSchedule = result['schedule'] ?? [];
        _error = null;
      } else {
        _error = result['error'] ?? 'Không thể tải lịch học';
        _classSchedule = [];
      }
    } catch (e) {
      _error = 'Lỗi: $e';
      _classSchedule = [];
    }

    _loading = false;
    notifyListeners();
  }

  // 3. Load members of a class
  Future<void> loadClassMembers(String classId, String? token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _attendanceService.getClassMembers(classId, token);
      
      if (result['success'] == true) {
        _classMembers = result['members'] ?? [];
        _error = null;
      } else {
        _error = result['error'] ?? 'Không thể tải danh sách học viên';
        _classMembers = [];
      }
    } catch (e) {
      _error = 'Lỗi: $e';
      _classMembers = [];
    }

    _loading = false;
    notifyListeners();
  }

  // 4. Load attendance for a specific session
  Future<void> loadSessionAttendance(
    String classId, 
    int sessionNumber, 
    String? token
  ) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _attendanceService.getSessionAttendance(
        classId, 
        sessionNumber, 
        token
      );
      
      if (result['success'] == true) {
        _sessionAttendances = result['attendances'] ?? [];
        _error = null;
      } else {
        _error = result['error'] ?? 'Không thể tải dữ liệu điểm danh';
        _sessionAttendances = [];
      }
    } catch (e) {
      _error = 'Lỗi: $e';
      _sessionAttendances = [];
    }

    _loading = false;
    notifyListeners();
  }

  // 5. Mark attendance for a student
  Future<bool> markAttendance({
    required String classId,
    required String userId,
    required int sessionNumber,
    required DateTime sessionDate,
    required bool isPresent,
    String notes = '',
    String? token,
  }) async {
    try {
      final result = await _attendanceService.markAttendance(
        classId: classId,
        userId: userId,
        sessionNumber: sessionNumber,
        sessionDate: sessionDate,
        isPresent: isPresent,
        notes: notes,
        token: token,
      );
      
      if (result['success'] == true) {
        // Reload session attendance to update UI
        await loadSessionAttendance(classId, sessionNumber, token);
        return true;
      } else {
        _error = result['error'] ?? 'Không thể điểm danh';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Lỗi: $e';
      notifyListeners();
      return false;
    }
  }

  // 6. Load all attendances for a class (optional - for overview)
  Future<void> loadClassAttendances(String classId, String? token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _attendanceService.getClassAttendances(classId, token);
      
      if (result['success'] == true) {
        _classAttendances = result['attendances'] ?? [];
        _error = null;
      } else {
        _error = result['error'] ?? 'Không thể tải dữ liệu điểm danh';
        _classAttendances = [];
      }
    } catch (e) {
      _error = 'Lỗi: $e';
      _classAttendances = [];
    }

    _loading = false;
    notifyListeners();
  }

  // Helper: Check if a user has been marked for attendance in a session
  bool isUserMarkedPresent(String userId, int sessionNumber) {
    return _sessionAttendances.any(
      (attendance) => 
        attendance.userId == userId && 
        attendance.sessionNumber == sessionNumber &&
        attendance.isPresent
    );
  }

  // Helper: Get attendance record for a specific user and session
  Attendance? getUserAttendance(String userId, int sessionNumber) {
    try {
      return _sessionAttendances.firstWhere(
        (attendance) => 
          attendance.userId == userId && 
          attendance.sessionNumber == sessionNumber
      );
    } catch (e) {
      return null;
    }
  }

  // NEW: Get full schedule without loading state
  Future<Map<String, dynamic>> getClassFullSchedule(String classId, String? token) async {
    try {
      final result = await _attendanceService.getClassFullSchedule(classId, token);
      return result;
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi: $e',
      };
    }
  }

  // NEW: Get user's attendance history for a specific class
  Future<Map<String, dynamic>> getUserAttendanceHistory({
    required String classId,
    required String userId,
    required String? token,
  }) async {
    try {
      final result = await _attendanceService.getUserAttendanceHistory(
        classId: classId,
        userId: userId,
        token: token,
      );
      return result;
    } catch (e) {
      return {
        'success': false,
        'error': 'Lỗi: $e',
      };
    }
  }

  // Clear all data
  void clearData() {
    _assignedClasses = [];
    _classSchedule = [];
    _classMembers = [];
    _sessionAttendances = [];
    _classAttendances = [];
    _error = null;
    _loading = false;
    notifyListeners();
  }
}
