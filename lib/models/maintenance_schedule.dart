class Technician {
  final String? name;
  final String? phone;
  final String? email;
  final String? company;

  Technician({this.name, this.phone, this.email, this.company});

  factory Technician.fromJson(Map<String, dynamic> json) {
    return Technician(
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      company: json['company'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
    'company': company,
  };
}

class PartUsed {
  final String? partName;
  final int? quantity;
  final double? cost;
  final String? supplier;

  PartUsed({this.partName, this.quantity, this.cost, this.supplier});

  factory PartUsed.fromJson(Map<String, dynamic> json) {
    return PartUsed(
      partName: json['partName'] as String?,
      quantity: json['quantity'] as int?,
      cost: json['cost'] != null ? (json['cost'] as num).toDouble() : null,
      supplier: json['supplier'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'partName': partName,
    'quantity': quantity,
    'cost': cost,
    'supplier': supplier,
  };
}

class CompletionReport {
  final String? summary;
  final List<String> issuesFound;
  final List<String> recommendedActions;
  final bool? warrantyAffected;
  final bool? followUpRequired;
  final DateTime? followUpDate;

  CompletionReport({
    this.summary,
    this.issuesFound = const [],
    this.recommendedActions = const [],
    this.warrantyAffected,
    this.followUpRequired,
    this.followUpDate,
  });

  factory CompletionReport.fromJson(Map<String, dynamic> json) {
    return CompletionReport(
      summary: json['summary'] as String?,
      issuesFound: (json['issuesFound'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      recommendedActions: (json['recommendedActions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      warrantyAffected: json['warrantyAffected'] as bool?,
      followUpRequired: json['followUpRequired'] as bool?,
      followUpDate: json['followUpDate'] != null ? DateTime.parse(json['followUpDate']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'summary': summary,
    'issuesFound': issuesFound,
    'recommendedActions': recommendedActions,
    'warrantyAffected': warrantyAffected,
    'followUpRequired': followUpRequired,
    'followUpDate': followUpDate?.toIso8601String(),
  };
}

class NotificationItem {
  final String? type;
  final DateTime? sentAt;
  final List<String> sentTo;
  final String? message;

  NotificationItem({this.type, this.sentAt, this.sentTo = const [], this.message});

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      type: json['type'] as String?,
      sentAt: json['sentAt'] != null ? DateTime.parse(json['sentAt']) : null,
      sentTo: (json['sentTo'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'sentAt': sentAt?.toIso8601String(),
    'sentTo': sentTo,
    'message': message,
  };
}

class MaintenanceSchedule {
  final String id;
  final String? issueReport;
  final String maintenanceType;
  final String targetType;
  final String? equipment;
  final String? room;
  final String title;
  final String description;
  final DateTime scheduledDate;
  final int estimatedDuration;
  final String createdBy;
  final Technician? technician;
  final String? internalStaff;
  final String priority;
  final String status;
  final double? estimatedCost;
  final double? actualCost;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? preMaintenanceNotes;
  final String? workPerformed;
  final List<PartUsed> partsUsed;
  final List<String> beforeImages;
  final List<String> afterImages;
  final int? qualityRating;
  final DateTime? nextMaintenanceDate;
  final String? nextMaintenanceType;
  final CompletionReport? completionReport;
  final List<NotificationItem> notifications;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaintenanceSchedule({
    required this.id,
    this.issueReport,
    required this.maintenanceType,
    required this.targetType,
    this.equipment,
    this.room,
    required this.title,
    required this.description,
    required this.scheduledDate,
    required this.estimatedDuration,
    required this.createdBy,
    this.technician,
    this.internalStaff,
    required this.priority,
    required this.status,
    this.estimatedCost,
    this.actualCost,
    this.startedAt,
    this.completedAt,
    this.preMaintenanceNotes,
    this.workPerformed,
    this.partsUsed = const [],
    this.beforeImages = const [],
    this.afterImages = const [],
    this.qualityRating,
    this.nextMaintenanceDate,
    this.nextMaintenanceType,
    this.completionReport,
    this.notifications = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory MaintenanceSchedule.fromJson(Map<String, dynamic> json) {
    return MaintenanceSchedule(
      id: json['_id'] as String? ?? '',
      issueReport: json['issueReport'] as String?,
      maintenanceType: json['maintenanceType'] as String,
      targetType: json['targetType'] as String,
      equipment: json['equipment'] as String?,
      room: json['room'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
      estimatedDuration: json['estimatedDuration'] as int,
      createdBy: json['createdBy'] as String,
      technician: json['assignedTo'] != null && json['assignedTo']['technician'] != null
          ? Technician.fromJson(json['assignedTo']['technician'] as Map<String, dynamic>)
          : null,
      internalStaff: json['assignedTo'] != null && json['assignedTo']['internalStaff'] != null
          ? json['assignedTo']['internalStaff'] as String
          : null,
      priority: json['priority'] as String,
      status: json['status'] as String? ?? 'scheduled',
      estimatedCost: json['estimatedCost'] != null ? (json['estimatedCost'] as num).toDouble() : null,
      actualCost: json['actualCost'] != null ? (json['actualCost'] as num).toDouble() : null,
      startedAt: json['startedAt'] != null ? DateTime.parse(json['startedAt']) : null,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      preMaintenanceNotes: json['preMaintenanceNotes'] as String?,
      workPerformed: json['workPerformed'] as String?,
      partsUsed: (json['partsUsed'] as List<dynamic>?)?.map((e) => PartUsed.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      beforeImages: (json['beforeImages'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      afterImages: (json['afterImages'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      qualityRating: json['qualityRating'] as int?,
      nextMaintenanceDate: json['nextMaintenanceDate'] != null ? DateTime.parse(json['nextMaintenanceDate']) : null,
      nextMaintenanceType: json['nextMaintenanceType'] as String?,
      completionReport: json['completionReport'] != null ? CompletionReport.fromJson(json['completionReport'] as Map<String, dynamic>) : null,
      notifications: (json['notifications'] as List<dynamic>?)?.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'issueReport': issueReport,
      'maintenanceType': maintenanceType,
      'targetType': targetType,
      'equipment': equipment,
      'room': room,
      'title': title,
      'description': description,
      'scheduledDate': scheduledDate.toIso8601String(),
      'estimatedDuration': estimatedDuration,
      'createdBy': createdBy,
      'assignedTo': {
        'technician': technician?.toJson(),
        'internalStaff': internalStaff,
      },
      'priority': priority,
      'status': status,
      'estimatedCost': estimatedCost,
      'actualCost': actualCost,
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'preMaintenanceNotes': preMaintenanceNotes,
      'workPerformed': workPerformed,
      'partsUsed': partsUsed.map((e) => e.toJson()).toList(),
      'beforeImages': beforeImages,
      'afterImages': afterImages,
      'qualityRating': qualityRating,
      'nextMaintenanceDate': nextMaintenanceDate?.toIso8601String(),
      'nextMaintenanceType': nextMaintenanceType,
      'completionReport': completionReport?.toJson(),
      'notifications': notifications.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
