import 'package:flutter/foundation.dart';

// --- Import Service và User model nếu bạn muốn sử dụng đối tượng thay vì chỉ ID ---
// import 'service.dart';
// import 'user.dart';

class Trainer {
  final String id; // Tương ứng với _id trong MongoDB
  final String fullName;
  final String email;
  final String phone;
  final String gender; // enum ["male", "female"]
  final String specialtyId; // Tương ứng với specialty: ObjectId (ref Service)
  final int experience;
  final String status; // enum ["active", "inactive", "terminated"]
  final String? terminatedReason;
  final bool isLocked;
  final String? userId; // Tương ứng với userId: ObjectId (ref User)
  final DateTime createdAt;
  final DateTime updatedAt;

  Trainer({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.gender,
    required this.specialtyId,
    required this.experience,
    required this.status,
    this.terminatedReason,
    this.isLocked = false,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Trainer.fromJson(Map<String, dynamic> json) {
    return Trainer(
      id: json['_id']?.toString() ?? '', // MongoDB _id
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      specialtyId: json['specialty']?.toString() ?? '',
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'active',
      terminatedReason: json['terminatedReason']?.toString(),
      isLocked: json['isLocked'] ?? false,
      userId: json['userId']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'gender': gender,
      'specialty': specialtyId,
      'experience': experience,
      'status': status,
      'terminatedReason': terminatedReason,
      'isLocked': isLocked,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Trainer copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? gender,
    String? specialtyId,
    int? experience,
    String? status,
    String? terminatedReason,
    bool? isLocked,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trainer(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      specialtyId: specialtyId ?? this.specialtyId,
      experience: experience ?? this.experience,
      status: status ?? this.status,
      terminatedReason: terminatedReason ?? this.terminatedReason,
      isLocked: isLocked ?? this.isLocked,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
