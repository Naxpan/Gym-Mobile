class ClassSchedule {
  final int dayOfWeek; // 0 = Chủ nhật, 1 = Thứ 2, ..., 6 = Thứ 7
  final String? startTime; // "HH:mm"
  final String? endTime;

  ClassSchedule({
    required this.dayOfWeek,
    this.startTime,
    this.endTime,
  });

  factory ClassSchedule.fromJson(Map<String, dynamic> json) {
    return ClassSchedule(
      dayOfWeek: json['dayOfWeek'] as int? ?? 0,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
  };
}

class GymClass {
  final String id;
  final String className;
  final String service;
  final String serviceName;
  final String? instructorId; // ID của instructor/trainer
  final String? instructorName;
  final String? description;
  final int maxMembers;
  final int currentMembers;
  final int totalSessions;
  final int currentSession;
  final double price;
  final DateTime startDate;
  final DateTime endDate;
  final List<ClassSchedule> schedule;
  final String status;
  final String? location; // Có thể null
  final String? requirements;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool? enrollmentPaymentStatus; // Trạng thái thanh toán của enrollment (null nếu chưa đăng ký)
  final List<DateTime>? cancelledDates; // Danh sách ngày bị hủy
  final Map<int, Map<String, dynamic>>? makeupSchedules; // Bản đồ buổi học: sessionNumber -> {date, startTime, endTime}

  GymClass({
    required this.id,
    required this.className,
    required this.service,
    required this.serviceName,
    this.instructorId,
    this.instructorName,
    this.description,
    required this.maxMembers,
    required this.currentMembers,
    required this.totalSessions,
    required this.currentSession,
    required this.price,
    required this.startDate,
    required this.endDate,
    required this.schedule,
    required this.status,
    required this.location,
    this.requirements,
    required this.createdAt,
    required this.updatedAt,
    this.enrollmentPaymentStatus,
    this.cancelledDates,
    this.makeupSchedules,
  });

  int get availableSlots => maxMembers - currentMembers;

  factory GymClass.fromJson(Map<String, dynamic> json) {
    // service có thể là Map hoặc String, ta lấy name nếu là Map
    String serviceName = '';
    String serviceId = '';
    String serviceImage = '';
    if (json['service'] is Map) {
      final s = json['service'] as Map<String, dynamic>;
      serviceName = s['name'] as String? ?? '';
      serviceId = s['_id'] as String? ?? '';
      serviceImage = s['image'] as String? ?? '';
    } else if (json['service'] is String) {
      serviceName = json['serviceName'] as String? ?? '';
      serviceId = json['service'] as String? ?? '';
    }
    
    // Parse instructor - có thể là Object với _id hoặc chỉ là String ID
    String? instructorId;
    String? instructorName;
    if (json['instructor'] is Map) {
      final instructor = json['instructor'] as Map<String, dynamic>;
      instructorId = instructor['_id'] as String? ?? instructor['id'] as String?;
      instructorName = instructor['fullName'] as String? ?? instructor['name'] as String?;
    } else if (json['instructor'] is String) {
      instructorId = json['instructor'] as String?;
      instructorName = json['instructorName'] as String?;
    } else {
      instructorName = json['instructorName'] as String?;
    }
    
    return GymClass(
      id: json['_id'] as String? ?? '',
      className: json['className'] as String,
      service: serviceId,
      serviceName: serviceName,
      instructorId: instructorId,
      instructorName: instructorName,
      description: json['description'] as String?,
      maxMembers: json['maxMembers'] as int,
      currentMembers: json['currentMembers'] as int? ?? 0,
      totalSessions: json['totalSessions'] as int,
      currentSession: json['currentSession'] as int? ?? 0,
      price: (json['price'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      schedule: (json['schedule'] as List<dynamic>?)?.map((e) => ClassSchedule.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      status: json['status'] as String? ?? 'upcoming',
      location: json['location'] as String?, // Cho phép null
      requirements: json['requirements'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      enrollmentPaymentStatus: json['enrollmentPaymentStatus'] as bool?, // Parse enrollment payment status
      cancelledDates: (json['cancelledDates'] as List<dynamic>?)?.map((e) => DateTime.parse(e as String)).toList(),
      makeupSchedules: (json['makeupSchedules'] as Map<String, dynamic>?)?.map(
        (key, value) => MapEntry(
          int.parse(key),
          {
            'date': value['date'] != null ? DateTime.parse(value['date'] as String) : null,
            'startTime': value['startTime'] as String?,
            'endTime': value['endTime'] as String?,
          },
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'className': className,
      'service': service,
      'serviceName': serviceName,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'description': description,
      'maxMembers': maxMembers,
      'currentMembers': currentMembers,
      'totalSessions': totalSessions,
      'currentSession': currentSession,
      'price': price,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'schedule': schedule.map((e) => e.toJson()).toList(),
      'status': status,
      'location': location,
      'requirements': requirements,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
