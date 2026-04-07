import 'package:flutter/foundation.dart';

// --- Import User và Class model nếu bạn muốn sử dụng đối tượng thay vì chỉ ID ---
// import 'user.dart';
// import 'class.dart';

// --- Model phụ cho MakeupSchedule ---
class MakeupSchedule {
  final DateTime? date;
  final String? startTime;
  final String? endTime;
  final String? location;

  MakeupSchedule({
    this.date,
    this.startTime,
    this.endTime,
    this.location,
  });

  factory MakeupSchedule.fromJson(Map<String, dynamic> json) {
    return MakeupSchedule(
      date: json['date'] != null ? DateTime.tryParse(json['date']?.toString() ?? '') : null,
      startTime: json['startTime']?.toString(),
      endTime: json['endTime']?.toString(),
      location: json['location']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date?.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'location': location,
    };
  }

  MakeupSchedule copyWith({
    DateTime? date,
    String? startTime,
    String? endTime,
    String? location,
  }) {
    return MakeupSchedule(
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
    );
  }
}

// --- Model Chính: ScheduleChangeRequest ---
class ScheduleChangeRequest {
  final String id; // Tương ứng với _id trong MongoDB
  final String trainerId; // Tương ứng với trainer: ObjectId
  final String classId; // Tương ứng với class: ObjectId
  final DateTime originalDate;
  final DateTime requestedDate;
  final String reason;
  final String urgency; // enum ["low", "medium", "high"]
  final String status; // enum ["pending", "approved", "rejected"]
  final String? adminResponse;
  final String? approvedById; // Tương ứng với approvedBy: ObjectId
  final DateTime? approvedAt;
  final MakeupSchedule? makeupSchedule;
  final DateTime createdAt; // Từ timestamps: true
  final DateTime updatedAt; // Từ timestamps: true

  ScheduleChangeRequest({
    required this.id,
    required this.trainerId,
    required this.classId,
    required this.originalDate,
    required this.requestedDate,
    required this.reason,
    this.urgency = 'medium', // Giá trị mặc định
    this.status = 'pending', // Giá trị mặc định
    this.adminResponse,
    this.approvedById,
    this.approvedAt,
    this.makeupSchedule,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ScheduleChangeRequest.fromJson(Map<String, dynamic> json) {
    // Parse trainerId - có thể là string hoặc object
    String trainerId = '';
    if (json['trainer'] is String) {
      trainerId = json['trainer'];
    } else if (json['trainer'] is Map) {
      trainerId = json['trainer']['_id']?.toString() ?? '';
    }

    // Parse classId - có thể là string hoặc object
    String classId = '';
    if (json['class'] is String) {
      classId = json['class'];
    } else if (json['class'] is Map) {
      classId = json['class']['_id']?.toString() ?? '';
    }

    // Parse approvedById - có thể là string hoặc object
    String? approvedById;
    if (json['approvedBy'] is String) {
      approvedById = json['approvedBy'];
    } else if (json['approvedBy'] is Map) {
      approvedById = json['approvedBy']['_id']?.toString();
    }

    return ScheduleChangeRequest(
      id: json['_id']?.toString() ?? '', // MongoDB _id
      trainerId: trainerId,
      classId: classId,
      originalDate: DateTime.tryParse(json['originalDate']?.toString() ?? '') ?? DateTime.now(),
      requestedDate: DateTime.tryParse(json['requestedDate']?.toString() ?? '') ?? DateTime.now(),
      reason: json['reason']?.toString() ?? '',
      urgency: json['urgency']?.toString() ?? 'medium',
      status: json['status']?.toString() ?? 'pending',
      adminResponse: json['adminResponse']?.toString(),
      approvedById: approvedById,
      approvedAt: json['approvedAt'] != null ? DateTime.tryParse(json['approvedAt']?.toString() ?? '') : null,
      makeupSchedule: json['makeupSchedule'] != null ? MakeupSchedule.fromJson(Map<String, dynamic>.from(json['makeupSchedule'])) : null,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'trainer': trainerId,
      'class': classId,
      'originalDate': originalDate.toIso8601String(),
      'requestedDate': requestedDate.toIso8601String(),
      'reason': reason,
      'urgency': urgency,
      'status': status,
      'adminResponse': adminResponse,
      'approvedBy': approvedById,
      'approvedAt': approvedAt?.toIso8601String(),
      'makeupSchedule': makeupSchedule?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Phương thức copyWith để tạo bản sao đối tượng với các trường được cập nhật
  ScheduleChangeRequest copyWith({
    String? id,
    String? trainerId,
    String? classId,
    DateTime? originalDate,
    DateTime? requestedDate,
    String? reason,
    String? urgency,
    String? status,
    String? adminResponse,
    String? approvedById,
    DateTime? approvedAt,
    MakeupSchedule? makeupSchedule,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleChangeRequest(
      id: id ?? this.id,
      trainerId: trainerId ?? this.trainerId,
      classId: classId ?? this.classId,
      originalDate: originalDate ?? this.originalDate,
      requestedDate: requestedDate ?? this.requestedDate,
      reason: reason ?? this.reason,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      adminResponse: adminResponse ?? this.adminResponse,
      approvedById: approvedById ?? this.approvedById,
      approvedAt: approvedAt ?? this.approvedAt,
      makeupSchedule: makeupSchedule ?? this.makeupSchedule,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
