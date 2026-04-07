import 'package:flutter/foundation.dart';

class Payment {
  final String id;
  final String userId;
  final double amount;
  final String method; // enum cho phương thức thanh toán
  final List<String> registrationIds; // Mảng các ObjectId của đăng ký liên quan
  final String status; // enum ["pending", "completed", "cancelled", "failed"]
  final String paymentType; // enum ["membership", "class", ...]
  final DateTime? completedAt;
  final String? rejectionReason;
  final String? approvedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Payment({
    required this.id,
    required this.userId,
    required this.amount,
    this.method = 'Chuyển khoản',
    this.registrationIds = const [],
    this.status = 'pending',
    this.paymentType = 'membership',
    this.completedAt,
    this.rejectionReason,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    List<String> parsedRegistrationIds = [];
    if (json['registrationIds'] != null && json['registrationIds'] is List) {
      for (var regId in json['registrationIds']) {
        if (regId != null) {
          parsedRegistrationIds.add(regId.toString());
        }
      }
    }

    return Payment(
      id: json['_id']?.toString() ?? '',
      userId: json['user']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: json['method']?.toString() ?? 'Chuyển khoản',
      registrationIds: parsedRegistrationIds,
      status: json['status']?.toString() ?? 'pending',
      paymentType: json['paymentType']?.toString() ?? 'membership',
      completedAt: json['completedAt'] != null ? DateTime.tryParse(json['completedAt']?.toString() ?? '') : null,
      rejectionReason: json['rejectionReason']?.toString(),
      approvedBy: json['approvedBy']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user': userId,
      'amount': amount,
      'method': method,
      'registrationIds': registrationIds,
      'status': status,
      'paymentType': paymentType,
      'completedAt': completedAt?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'approvedBy': approvedBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Payment copyWith({
    String? id,
    String? userId,
    double? amount,
    String? method,
    List<String>? registrationIds,
    String? status,
    String? paymentType,
    DateTime? completedAt,
    String? rejectionReason,
    String? approvedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Payment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      registrationIds: registrationIds ?? this.registrationIds,
      status: status ?? this.status,
      paymentType: paymentType ?? this.paymentType,
      completedAt: completedAt ?? this.completedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      approvedBy: approvedBy ?? this.approvedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
