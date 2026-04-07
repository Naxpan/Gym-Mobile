class IssueImage {
  final String? filename;
  final String? originalName;
  final String? mimetype;
  final int? size;
  final String? url;
  final String? description;
  final DateTime? uploadedAt;

  IssueImage({
    this.filename,
    this.originalName,
    this.mimetype,
    this.size,
    this.url,
    this.description,
    this.uploadedAt,
  });

  factory IssueImage.fromJson(Map<String, dynamic> json) {
    return IssueImage(
      filename: json['filename'] as String?,
      originalName: json['originalName'] as String?,
      mimetype: json['mimetype'] as String?,
      size: json['size'] as int?,
      url: json['url'] as String?,
      description: json['description'] as String?,
      uploadedAt: json['uploadedAt'] != null ? DateTime.parse(json['uploadedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'filename': filename,
    'originalName': originalName,
    'mimetype': mimetype,
    'size': size,
    'url': url,
    'description': description,
    'uploadedAt': uploadedAt?.toIso8601String(),
  };
}

class IssueReport {
  final String id;
  final String reportedBy;
  final String reportType;
  final String? equipment;
  final String? room;
  final String issueType;
  final String title;
  final String description;
  final String severity;
  final String priority;
  final List<IssueImage> images;
  final String status;
  final String? acknowledgedBy;
  final DateTime? acknowledgedAt;
  final String? assignedTo;
  final String? adminNotes;
  final String? maintenanceSchedule;
  final DateTime? expectedResolutionDate;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final String? resolutionNotes;
  final double? repairCost;
  final bool followUpRequired;
  final DateTime? followUpDate;
  final String? followUpNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  IssueReport({
    required this.id,
    required this.reportedBy,
    required this.reportType,
    this.equipment,
    this.room,
    required this.issueType,
    required this.title,
    required this.description,
    required this.severity,
    required this.priority,
    required this.images,
    required this.status,
    this.acknowledgedBy,
    this.acknowledgedAt,
    this.assignedTo,
    this.adminNotes,
    this.maintenanceSchedule,
    this.expectedResolutionDate,
    this.resolvedAt,
    this.resolvedBy,
    this.resolutionNotes,
    this.repairCost,
    required this.followUpRequired,
    this.followUpDate,
    this.followUpNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory IssueReport.fromJson(Map<String, dynamic> json) {
    return IssueReport(
      id: json['_id'] as String? ?? '',
      reportedBy: json['reportedBy'] as String,
      reportType: json['reportType'] as String,
      equipment: json['equipment'] as String?,
      room: json['room'] as String?,
      issueType: json['issueType'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      severity: json['severity'] as String? ?? 'medium',
      priority: json['priority'] as String? ?? 'normal',
      images: (json['images'] as List<dynamic>?)?.map((e) => IssueImage.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      status: json['status'] as String? ?? 'reported',
      acknowledgedBy: json['acknowledgedBy'] as String?,
      acknowledgedAt: json['acknowledgedAt'] != null ? DateTime.parse(json['acknowledgedAt']) : null,
      assignedTo: json['assignedTo'] as String?,
      adminNotes: json['adminNotes'] as String?,
      maintenanceSchedule: json['maintenanceSchedule'] as String?,
      expectedResolutionDate: json['expectedResolutionDate'] != null ? DateTime.parse(json['expectedResolutionDate']) : null,
      resolvedAt: json['resolvedAt'] != null ? DateTime.parse(json['resolvedAt']) : null,
      resolvedBy: json['resolvedBy'] as String?,
      resolutionNotes: json['resolutionNotes'] as String?,
      repairCost: json['repairCost'] != null ? (json['repairCost'] as num).toDouble() : null,
      followUpRequired: json['followUpRequired'] as bool? ?? false,
      followUpDate: json['followUpDate'] != null ? DateTime.parse(json['followUpDate']) : null,
      followUpNotes: json['followUpNotes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reportedBy': reportedBy,
      'reportType': reportType,
      'equipment': equipment,
      'room': room,
      'issueType': issueType,
      'title': title,
      'description': description,
      'severity': severity,
      'priority': priority,
      'images': images.map((e) => e.toJson()).toList(),
      'status': status,
      'acknowledgedBy': acknowledgedBy,
      'acknowledgedAt': acknowledgedAt?.toIso8601String(),
      'assignedTo': assignedTo,
      'adminNotes': adminNotes,
      'maintenanceSchedule': maintenanceSchedule,
      'expectedResolutionDate': expectedResolutionDate?.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
      'resolvedBy': resolvedBy,
      'resolutionNotes': resolutionNotes,
      'repairCost': repairCost,
      'followUpRequired': followUpRequired,
      'followUpDate': followUpDate?.toIso8601String(),
      'followUpNotes': followUpNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
