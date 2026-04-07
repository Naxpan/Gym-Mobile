import 'package:flutter/foundation.dart'; // Required for @required

// --- Model phụ cho Warranty ---
class Warranty {
  final DateTime? expiryDate;
  final String? provider;
  final String? terms;

  Warranty({this.expiryDate, this.provider, this.terms});

  factory Warranty.fromJson(Map<String, dynamic> json) {
    return Warranty(
      expiryDate: json['expiryDate'] != null ? DateTime.tryParse(json['expiryDate']) : null,
      provider: json['provider']?.toString(),
      terms: json['terms']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'expiryDate': expiryDate?.toIso8601String(),
      'provider': provider,
      'terms': terms,
    };
  }
}

// --- Model phụ cho Specifications ---
class Specifications {
  final double? weight;
  final String? dimensions;
  final String? powerRequirement;
  final double? maxCapacity;
  final dynamic other; // Sử dụng dynamic vì có thể là bất kỳ kiểu gì (Mixed)

  Specifications({
    this.weight,
    this.dimensions,
    this.powerRequirement,
    this.maxCapacity,
    this.other,
  });

  factory Specifications.fromJson(Map<String, dynamic> json) {
    return Specifications(
      weight: (json['weight'] as num?)?.toDouble(),
      dimensions: json['dimensions']?.toString(),
      powerRequirement: json['powerRequirement']?.toString(),
      maxCapacity: (json['maxCapacity'] as num?)?.toDouble(),
      other: json['other'], // Giữ nguyên kiểu dữ liệu gốc nếu là Mixed
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weight': weight,
      'dimensions': dimensions,
      'powerRequirement': powerRequirement,
      'maxCapacity': maxCapacity,
      'other': other,
    };
  }
}

// --- Model phụ cho Supplier ---
class Supplier {
  final String? name;
  final String? contact;
  final String? email;

  Supplier({this.name, this.contact, this.email});

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      name: json['name']?.toString(),
      contact: json['contact']?.toString(),
      email: json['email']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'contact': contact,
      'email': email,
    };
  }
}

// --- Model phụ cho CurrentIssues ---
// Do là một mảng các string đơn giản, ta có thể dùng List<String> trực tiếp
// Nếu có cấu trúc phức tạp hơn, cần tạo class riêng.

// --- Model phụ cho ReportHistory ---
class ReportHistory {
  final String reportedBy; // ObjectId User
  final DateTime reportedAt;
  final String issueType; // enum ["malfunction", "damage", "wear", "safety_concern", "needs_cleaning", "other"]
  final String description;
  final String severity; // enum ["low", "medium", "high", "critical"]
  final List<String> images; // List<String> cho URLs hình ảnh
  final bool isResolved;
  final DateTime? resolvedAt;
  final String? resolvedBy; // ObjectId User
  final String? adminNotes;

  ReportHistory({
    required this.reportedBy,
    required this.reportedAt,
    required this.issueType,
    required this.description,
    required this.severity,
    required this.images,
    required this.isResolved,
    this.resolvedAt,
    this.resolvedBy,
    this.adminNotes,
  });

  factory ReportHistory.fromJson(Map<String, dynamic> json) {
    List<String> imageList = [];
    if (json['images'] != null && json['images'] is List) {
      for (var img in json['images']) {
        if (img != null) {
          imageList.add(img.toString());
        }
      }
    }

    return ReportHistory(
      reportedBy: json['reportedBy']?.toString() ?? '',
      reportedAt: DateTime.tryParse(json['reportedAt'] ?? '') ?? DateTime.now(),
      issueType: json['issueType']?.toString() ?? 'other',
      description: json['description']?.toString() ?? '',
      severity: json['severity']?.toString() ?? 'medium',
      images: imageList,
      isResolved: json['isResolved'] ?? false,
      resolvedAt: json['resolvedAt'] != null ? DateTime.tryParse(json['resolvedAt']) : null,
      resolvedBy: json['resolvedBy']?.toString(),
      adminNotes: json['adminNotes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reportedBy': reportedBy,
      'reportedAt': reportedAt.toIso8601String(),
      'issueType': issueType,
      'description': description,
      'severity': severity,
      'images': images,
      'isResolved': isResolved,
      'resolvedAt': resolvedAt?.toIso8601String(),
      'resolvedBy': resolvedBy,
      'adminNotes': adminNotes,
    };
  }
}

// --- Model Chính ---
class Equipment {
  final String id; // MongoDB _id
  final String equipmentName;
  final String equipmentCode;
  final String category; // enum ["cardio", "strength", ...]
  final String? brand;
  final int quantity;
  final DateTime purchaseDate;
  final double purchasePrice;
  final String condition; // enum ["excellent", "good", ...]
  final String status; // enum ["available", "in-use", ...]
  final String room; // ObjectId Room
  final Warranty? warranty;
  final DateTime? lastMaintenanceDate;
  final DateTime? nextMaintenanceDate;
  final Specifications? specifications;
  final Supplier? supplier;
  final List<String> currentIssues; // List<String>
  final String? lastReportedBy; // ObjectId User
  final DateTime? lastReportedAt;
  final List<ReportHistory> reportHistory;

  Equipment({
    required this.id,
    required this.equipmentName,
    required this.equipmentCode,
    required this.category,
    this.brand,
    required this.quantity,
    required this.purchaseDate,
    required this.purchasePrice,
    required this.condition,
    required this.status,
    required this.room,
    this.warranty,
    this.lastMaintenanceDate,
    this.nextMaintenanceDate,
    this.specifications,
    this.supplier,
    this.currentIssues = const [], // Giá trị mặc định là list rỗng
    this.lastReportedBy,
    this.lastReportedAt,
    this.reportHistory = const [], // Giá trị mặc định là list rỗng
  });

  factory Equipment.fromJson(Map<String, dynamic> json) {
    List<String> currentIssuesList = [];
    if (json['currentIssues'] != null && json['currentIssues'] is List) {
      for (var issue in json['currentIssues']) {
        if (issue != null) {
          currentIssuesList.add(issue.toString());
        }
      }
    }

    List<ReportHistory> reportHistoryList = [];
    if (json['reportHistory'] != null && json['reportHistory'] is List) {
      for (var report in json['reportHistory']) {
        if (report is Map<String, dynamic>) {
          try {
            reportHistoryList.add(ReportHistory.fromJson(report));
          } catch (e) {
            print("Error parsing report history: $e");
          }
        }
      }
    }

    return Equipment(
      id: json['_id']?.toString() ?? '',
      equipmentName: json['equipmentName']?.toString() ?? '',
      equipmentCode: json['equipmentCode']?.toString() ?? '',
      category: json['category']?.toString() ?? 'other',
      brand: json['brand']?.toString(),
      quantity: json['quantity'] ?? 1,
      purchaseDate: DateTime.tryParse(json['purchaseDate'] ?? '') ?? DateTime.now(),
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble() ?? 0.0,
      condition: json['condition']?.toString() ?? 'excellent',
      status: json['status']?.toString() ?? 'available',
      room: json['room']?.toString() ?? '',
      warranty: json['warranty'] != null ? Warranty.fromJson(Map<String, dynamic>.from(json['warranty'])) : null,
      lastMaintenanceDate: json['lastMaintenanceDate'] != null ? DateTime.tryParse(json['lastMaintenanceDate']) : null,
      nextMaintenanceDate: json['nextMaintenanceDate'] != null ? DateTime.tryParse(json['nextMaintenanceDate']) : null,
      specifications: json['specifications'] != null ? Specifications.fromJson(Map<String, dynamic>.from(json['specifications'])) : null,
      supplier: json['supplier'] != null ? Supplier.fromJson(Map<String, dynamic>.from(json['supplier'])) : null,
      currentIssues: currentIssuesList,
      lastReportedBy: json['lastReportedBy']?.toString(),
      lastReportedAt: json['lastReportedAt'] != null ? DateTime.tryParse(json['lastReportedAt']) : null,
      reportHistory: reportHistoryList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'equipmentName': equipmentName,
      'equipmentCode': equipmentCode,
      'category': category,
      'brand': brand,
      'quantity': quantity,
      'purchaseDate': purchaseDate.toIso8601String(),
      'purchasePrice': purchasePrice,
      'condition': condition,
      'status': status,
      'room': room,
      'warranty': warranty?.toJson(),
      'lastMaintenanceDate': lastMaintenanceDate?.toIso8601String(),
      'nextMaintenanceDate': nextMaintenanceDate?.toIso8601String(),
      'specifications': specifications?.toJson(),
      'supplier': supplier?.toJson(),
      'currentIssues': currentIssues,
      'lastReportedBy': lastReportedBy,
      'lastReportedAt': lastReportedAt?.toIso8601String(),
      'reportHistory': reportHistory.map((report) => report.toJson()).toList(),
    };
  }

  // copyWith method
  Equipment copyWith({
    String? id,
    String? equipmentName,
    String? equipmentCode,
    String? category,
    String? brand,
    int? quantity,
    DateTime? purchaseDate,
    double? purchasePrice,
    String? condition,
    String? status,
    String? room,
    Warranty? warranty,
    DateTime? lastMaintenanceDate,
    DateTime? nextMaintenanceDate,
    Specifications? specifications,
    Supplier? supplier,
    List<String>? currentIssues,
    String? lastReportedBy,
    DateTime? lastReportedAt,
    List<ReportHistory>? reportHistory,
  }) {
    return Equipment(
      id: id ?? this.id,
      equipmentName: equipmentName ?? this.equipmentName,
      equipmentCode: equipmentCode ?? this.equipmentCode,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      quantity: quantity ?? this.quantity,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      condition: condition ?? this.condition,
      status: status ?? this.status,
      room: room ?? this.room,
      warranty: warranty ?? this.warranty,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      nextMaintenanceDate: nextMaintenanceDate ?? this.nextMaintenanceDate,
      specifications: specifications ?? this.specifications,
      supplier: supplier ?? this.supplier,
      currentIssues: currentIssues ?? this.currentIssues,
      lastReportedBy: lastReportedBy ?? this.lastReportedBy,
      lastReportedAt: lastReportedAt ?? this.lastReportedAt,
      reportHistory: reportHistory ?? this.reportHistory,
    );
  }
}
