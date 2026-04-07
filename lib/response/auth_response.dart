// import 'user.dart'; // Import User model - Đảm bảo dòng này có trong file của bạn

// Định nghĩa Model User (Nếu User chưa được định nghĩa ở nơi khác và cần thiết)
// Nếu User đã có sẵn trong lib/models/user.dart, bạn chỉ cần import nó.
// Ví dụ: import 'user.dart';
// Nếu User định nghĩa ngay trong file này hoặc bạn muốn đảm bảo nó có ở đây:
class User {
  final String id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });

  // Factory constructor to create a User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Handle potential differences in ID field name ('_id' or 'id')
    // Use ?? '' as a fallback if key is missing or value is null
    return User(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  // Helper to convert User to Map for debugging or saving
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}


class AuthResponse {
  final bool success;
  final String message;
  final String? token; // Token có thể null nếu đăng ký/login thất bại
  final User? user;   // User có thể null nếu đăng ký/login thất bại

  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  // Factory constructor to create an AuthResponse from JSON
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Default values in case parsing fails or keys are missing
    bool success = json['success'] ?? false; // Default success to false
    String message = json['message']?.toString() ?? 'An unknown error occurred'; // Default message

    // Safely parse token
    String? token = json['token']?.toString() ?? json['data']?['token']?.toString();

    // Safely parse user
    User? user;
    try {
      if (json['user'] != null && json['user'] is Map<String, dynamic>) {
        user = User.fromJson(Map<String, dynamic>.from(json['user']));
      } else if (json['data'] != null && json['data'] is Map<String, dynamic> && json['data']['user'] != null && json['data']['user'] is Map<String, dynamic>) {
        user = User.fromJson(Map<String, dynamic>.from(json['data']['user']));
      }
      // If token or user info are present, we might consider success to be true
      // unless the API explicitly sets success: false
      if (token != null || user != null) {
        // If backend returns token/user, assume success unless explicitly false
        if (json['success'] != null) {
          success = json['success'];
        } else {
          success = true; // Assume success if token/user exists and success flag is missing
        }
      } else {
        // If neither token nor user found, and success flag is explicitly false, then it's a failure
        if (json['success'] != null && json['success'] == false) {
          success = false;
        }
        // Otherwise, rely on the default success = false
      }
      if (json['message'] != null) {
        message = json['message'].toString();
      } else if (json['data'] != null && json['data'] is Map<String, dynamic> && json['data']['message'] != null) {
        message = json['data']['message'].toString();
      }


    } catch (e) {
      print("Error parsing user data in AuthResponse: $e");
      // If user parsing fails, we still want to return AuthResponse, but user will be null
      success = false; // Consider it a failure if essential user data parsing fails
      message = 'Failed to parse user data.';
    }

    // Final check: if message indicates an error and success is true, set success to false
    if (message.toLowerCase().contains('failed') || message.toLowerCase().contains('error')) {
      success = false;
    }


    return AuthResponse(
      success: success,
      message: message,
      token: token,
      user: user,
    );
  }

  // Helper to create a default/error AuthResponse
  factory AuthResponse.error(String message) {
    return AuthResponse(
      success: false,
      message: message,
      token: null,
      user: null,
    );
  }
}
