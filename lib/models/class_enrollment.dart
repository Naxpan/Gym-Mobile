import 'package:flutter/foundation.dart'; // Required for @required

// Import các model khác nếu cần (ví dụ: User, Class)
// Ví dụ: import 'user.dart';
// Ví dụ: import 'class.dart';

class ClassEnrollment {
  final String id; // Tương ứng với _id trong MongoDB
  final String userId; // Tương ứng với user: ObjectId
  final String classId; // Tương ứng với class: ObjectId
  final DateTime enrollmentDate;
  final bool paymentStatus;
  final String status; // Tương ứng với enum ["active", "paused", "completed", "cancelled"]
  final int remainingSessions;
  final List<AttendanceRecord> attendanceRecord;
  final DateTime createdAt; // Từ timestamps: true
  final DateTime updatedAt; // Từ timestamps: true

  ClassEnrollment({
    required this.id,
    required this.userId,
    required this.classId,
    required this.enrollmentDate,
    required this.paymentStatus,
    required this.status,
    required this.remainingSessions,
    required this.attendanceRecord,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor để tạo object từ Map (JSON)
  factory ClassEnrollment.fromJson(Map<String, dynamic> json) {
    // Parse attendanceRecord
    List<AttendanceRecord> attendanceList = [];
    if (json['attendanceRecord'] != null && json['attendanceRecord'] is List) {
      for (var record in json['attendanceRecord']) {
        if (record is Map<String, dynamic>) {
          try {
            attendanceList.add(AttendanceRecord.fromJson(record));
          } catch (e) {
            print("Error parsing attendance record: $e");
            // Xử lý lỗi nếu cần, ví dụ: bỏ qua bản ghi lỗi hoặc ghi log
          }
        }
      }
    }

    return ClassEnrollment(
      id: json['_id'] ?? '', // MongoDB thường dùng _id
      userId: json['user'] ?? '', // Lấy ID của user
      classId: json['class'] ?? '', // Lấy ID của class
      enrollmentDate: DateTime.tryParse(json['enrollmentDate'] ?? '') ?? DateTime.now(),
      paymentStatus: json['paymentStatus'] ?? false,
      status: json['status'] ?? 'active',
      remainingSessions: json['remainingSessions'] ?? 0,
      attendanceRecord: attendanceList,
      // Parse createdAt và updatedAt từ định dạng ISO 8601 hoặc định dạng khác
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  // Method để convert object thành Map (JSON) nếu cần gửi đi
  Map<String, dynamic> toJson() {
    // Không gửi id khi tạo mới enrollment
    final Map<String, dynamic> data = {
      'userId': userId,
      'classId': classId,
      'enrollmentDate': enrollmentDate.toIso8601String(),
      'paymentStatus': paymentStatus,
      'status': status,
      'remainingSessions': remainingSessions,
      'attendanceRecord': attendanceRecord.map((record) => record.toJson()).toList(),
    };
    
    // Chỉ thêm id nếu đang update (id đã tồn tại)
    if (id.isNotEmpty) {
      data['_id'] = id;
    }
    
    return data;
  }

  // Helper để copy object với một vài thay đổi (hữu ích cho state management)
  ClassEnrollment copyWith({
    String? id,
    String? userId,
    String? classId,
    DateTime? enrollmentDate,
    bool? paymentStatus,
    String? status,
    int? remainingSessions,
    List<AttendanceRecord>? attendanceRecord,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClassEnrollment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      classId: classId ?? this.classId,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      remainingSessions: remainingSessions ?? this.remainingSessions,
      attendanceRecord: attendanceRecord ?? this.attendanceRecord,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Model phụ cho Attendance Record
class AttendanceRecord {
  final int sessionNumber;
  final DateTime date;
  final bool attended;
  final String note;

  AttendanceRecord({
    required this.sessionNumber,
    required this.date,
    required this.attended,
    this.note = '',
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      sessionNumber: json['sessionNumber'] ?? 0,
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      attended: json['attended'] ?? false,
      note: json['note'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionNumber': sessionNumber,
      'date': date.toIso8601String(),
      'attended': attended,
      'note': note,
    };
  }

  AttendanceRecord copyWith({
    int? sessionNumber,
    DateTime? date,
    bool? attended,
    String? note,
  }) {
    return AttendanceRecord(
      sessionNumber: sessionNumber ?? this.sessionNumber,
      date: date ?? this.date,
      attended: attended ?? this.attended,
      note: note ?? this.note,
    );
  }
}
