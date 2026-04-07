class Membership {
  final String id;
  final String user;
  final String type;
  final DateTime? startDate; // Nullable - chưa được admin xác nhận
  final DateTime? endDate;   // Nullable - chưa được admin xác nhận
  final double price;
  final String status;
  final bool paymentStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  Membership({
    required this.id,
    required this.user,
    required this.type,
    this.startDate,    // Optional
    this.endDate,      // Optional
    required this.price,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['_id'] as String? ?? '',
      user: json['user'] as String? ?? '',
      type: json['type'] as String? ?? '',
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate'] as String) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
      price: json['price'] != null ? (json['price'] as num).toDouble() : 0.0,
      status: json['status'] as String? ?? 'pending_payment',
      paymentStatus: json['paymentStatus'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user,
      'type': type,
      if (startDate != null) 'startDate': startDate!.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
      'price': price,
      'status': status,
      'paymentStatus': paymentStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
