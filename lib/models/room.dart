class RoomReport {
  final String? reportedBy;
  final DateTime? reportedAt;
  final String? condition;
  final List<String> issues;
  final String? description;
  final String? priority;

  RoomReport({
    this.reportedBy,
    this.reportedAt,
    this.condition,
    this.issues = const [],
    this.description,
    this.priority,
  });

  factory RoomReport.fromJson(Map<String, dynamic> json) {
    return RoomReport(
      reportedBy: json['reportedBy'] as String?,
      reportedAt: json['reportedAt'] != null ? DateTime.parse(json['reportedAt']) : null,
      condition: json['condition'] as String?,
      issues: (json['issues'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      description: json['description'] as String?,
      priority: json['priority'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'reportedBy': reportedBy,
    'reportedAt': reportedAt?.toIso8601String(),
    'condition': condition,
    'issues': issues,
    'description': description,
    'priority': priority,
  };
}

class Room {
  final String id;
  final String roomName;
  final String roomCode;
  final String location;
  final int capacity;
  final double area;
  final String status;
  final List<String> facilities;
  final String? description;
  final String currentCondition;
  final String? lastInspectedBy;
  final DateTime? lastInspectedAt;
  final List<RoomReport> reportHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  Room({
    required this.id,
    required this.roomName,
    required this.roomCode,
    required this.location,
    required this.capacity,
    required this.area,
    required this.status,
    required this.facilities,
    this.description,
    required this.currentCondition,
    this.lastInspectedBy,
    this.lastInspectedAt,
    this.reportHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['_id'] as String? ?? '',
      roomName: json['roomName'] as String,
      roomCode: json['roomCode'] as String,
      location: json['location'] as String,
      capacity: json['capacity'] as int,
      area: (json['area'] as num).toDouble(),
      status: json['status'] as String? ?? 'active',
      facilities: (json['facilities'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      description: json['description'] as String?,
      currentCondition: json['currentCondition'] as String? ?? 'good',
      lastInspectedBy: json['lastInspectedBy'] as String?,
      lastInspectedAt: json['lastInspectedAt'] != null ? DateTime.parse(json['lastInspectedAt']) : null,
      reportHistory: (json['reportHistory'] as List<dynamic>?)?.map((e) => RoomReport.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomName': roomName,
      'roomCode': roomCode,
      'location': location,
      'capacity': capacity,
      'area': area,
      'status': status,
      'facilities': facilities,
      'description': description,
      'currentCondition': currentCondition,
      'lastInspectedBy': lastInspectedBy,
      'lastInspectedAt': lastInspectedAt?.toIso8601String(),
      'reportHistory': reportHistory.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
