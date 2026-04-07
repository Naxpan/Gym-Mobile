class Attendance {
  final String id;
  final String classId;
  final String userId;
  final int sessionNumber;
  final DateTime sessionDate;
  final bool isPresent;
  final DateTime? checkinTime;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Attendance({
    required this.id,
    required this.classId,
    required this.userId,
    required this.sessionNumber,
    required this.sessionDate,
    required this.isPresent,
    this.checkinTime,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    // Parse userId - có thể là String hoặc Object với _id
    String userId;
    if (json['userId'] is String) {
      userId = json['userId'] as String;
    } else if (json['userId'] is Map) {
      final userObj = json['userId'] as Map<String, dynamic>;
      userId = userObj['_id'] as String? ?? userObj['id'] as String? ?? '';
    } else {
      userId = '';
    }

    return Attendance(
      id: json['_id'] as String? ?? '',
      classId: json['classId'] as String,
      userId: userId,
      sessionNumber: json['sessionNumber'] as int,
      sessionDate: DateTime.parse(json['sessionDate'] as String),
      isPresent: json['isPresent'] as bool? ?? false,
      checkinTime: json['checkinTime'] != null && json['checkinTime'] != ''
          ? DateTime.parse(json['checkinTime'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'classId': classId,
      'userId': userId,
      'sessionNumber': sessionNumber,
      'sessionDate': sessionDate.toIso8601String(),
      'isPresent': isPresent,
      'checkinTime': checkinTime != null ? checkinTime!.toIso8601String() : null,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
