class Membership {
  final String? id;
  final String? type;
  final DateTime? startDate;
  final DateTime? endDate;
  Membership({this.id, this.type, this.startDate, this.endDate});
  factory Membership.fromJson(Map<String, dynamic> json) {
    print('=== MEMBERSHIP PARSING DEBUG ===');
    print('Raw membership JSON: $json');
    return Membership(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      type: json['type']?.toString(),
      startDate: User._parseDate(json['startDate']?.toString()),
      endDate: User._parseDate(json['endDate']?.toString()),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'startDate': startDate?.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
  };
}

class Avatar {
  final String? publicId;
  final String? url;
  Avatar({this.publicId, this.url});
  factory Avatar.fromJson(Map<String, dynamic> json) {
    return Avatar(
      publicId: json['public_id']?.toString(),
      url: json['url']?.toString(),
    );
  }
  Map<String, dynamic> toJson() => {
    'public_id': publicId,
    'url': url,
  };
}

class User {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String? password;
  final String? phone;
  final String? address;
  final DateTime? dob;
  final String? gender;
  final String? role;
  final Membership? membership;
  final Avatar? avatar;
  final bool? isAccountLocked;
  final String? lockReason;
  final DateTime? lockUntil;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.password,
    this.phone,
    this.address,
    this.dob,
    this.gender,
    this.role,
    this.membership,
    this.avatar,
    this.isAccountLocked,
    this.lockReason,
    this.lockUntil,
    this.createdAt,
    this.updatedAt,
  });

  // Factory constructor to create a User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    print('=== USER PARSING DEBUG ===');
    print('Raw user JSON keys: ${json.keys.toList()}');
    print('Membership field present: ${json.containsKey('membership')}');
    print('Membership value: ${json['membership']}');
    
    // Parse membership - chỉ tạo object nếu đã được admin xác nhận (có startDate và endDate)
    Membership? membership;
    if (json['membership'] != null && json['membership'] is Map) {
      final membershipMap = Map<String, dynamic>.from(json['membership']);
      // CHỈ tạo membership nếu đã có startDate VÀ endDate (đã được admin xác nhận)
      if (membershipMap.isNotEmpty && 
          membershipMap['_id'] != null && 
          membershipMap['startDate'] != null && 
          membershipMap['endDate'] != null) {
        try {
          membership = Membership.fromJson(membershipMap);
        } catch (e) {
          print('Error parsing membership: $e');
          membership = null;
        }
      }
    }
    
    return User(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      password: json['password']?.toString(),
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      dob: _parseDate(json['dob']?.toString()),
      gender: json['gender']?.toString(),
      role: json['role']?.toString(),
      membership: membership,
      avatar: json['avatar'] != null ? Avatar.fromJson(Map<String, dynamic>.from(json['avatar'])) : null,
      isAccountLocked: json['isAccountLocked'] is bool ? json['isAccountLocked'] : (json['isAccountLocked']?.toString() == 'true'),
      lockReason: json['lockReason']?.toString(),
      lockUntil: _parseDate(json['lockUntil']?.toString()),
      createdAt: _parseDate(json['createdAt']?.toString()),
      updatedAt: _parseDate(json['updatedAt']?.toString()),
    );
  }

  // Helper method to convert User object back to JSON (if needed for sending data)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'fullName': fullName,
      'password': password,
      'phone': phone,
      'address': address,
      'dob': dob?.toIso8601String(),
      'gender': gender,
      'role': role,
      'membership': membership?.toJson(),
      'avatar': avatar?.toJson(),
      'isAccountLocked': isAccountLocked,
      'lockReason': lockReason,
      'lockUntil': lockUntil?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // --- Helper function to parse date string ---
  // Cần đảm bảo định dạng ngày tháng mà backend trả về khớp với định dạng ở đây
  // Ví dụ: '2023-10-27T10:30:00.000Z' hoặc '2023-10-27'
  static DateTime? _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }
    try {
      // Thử parse theo định dạng ISO 8601 (phổ biến)
      return DateTime.parse(dateString);
    } catch (e) {
      print("Could not parse date string: $dateString. Error: $e");
      // Thử các định dạng khác nếu cần, ví dụ:
      // try { return DateFormat('yyyy-MM-dd').parse(dateString); } catch (e) {}
      return null; // Trả về null nếu không parse được
    }
  }
}
