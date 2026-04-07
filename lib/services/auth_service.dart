import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

// --- Model User và AuthResponse (giữ nguyên như cũ) ---
class User {
  final String id;
  final String name;
  final String email;
  User({required this.id, required this.name, required this.email});
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
  Map<String, dynamic> toJson() { return {'id': id, 'name': name, 'email': email}; }
}

class AuthResponse {
  final bool success;
  final String message;
  final String? token;
  final User? user;
  AuthResponse({required this.success, required this.message, this.token, this.user});
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    User? parsedUser;
    if (json['user'] != null) {
      try { parsedUser = User.fromJson(Map<String, dynamic>.from(json['user'])); } catch (e) { print("Error parsing user: $e"); }
    } else if (json['data'] != null && json['data']['user'] != null) {
      try { parsedUser = User.fromJson(Map<String, dynamic>.from(json['data']['user'])); } catch (e) { print("Error parsing nested user: $e"); }
    }
    String? parsedToken = json['token']?.toString() ?? json['data']?['token']?.toString();
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? json['data']?['message']?.toString() ?? 'An unknown error occurred',
      token: parsedToken,
      user: parsedUser,
    );
  }
  factory AuthResponse.error(String message) { return AuthResponse(success: false, message: message, token: null, user: null); }
}
// --- ---

class AuthService {
  final String baseUrl = kDebugMode ? 'http://10.0.2.2:5000/api/auth' : 'http://localhost:5000/api/auth';
  // Đổi mật khẩu
  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword, {String? token}) async {
    try {
      print('Attempting to change password...');
      final response = await http.put(
        Uri.parse(kDebugMode ? 'http://10.0.2.2:5000/api/users/change-password' : 'http://localhost:5000/api/users/change-password'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'currentPassword': oldPassword,
          'newPassword': newPassword,
        }),
      );
      
      print('Change password response status: ${response.statusCode}');
      print('Change password response body: ${response.body}');
      
      // Kiểm tra xem response có phải JSON không
      if (response.body.startsWith('<!DOCTYPE') || response.body.startsWith('<html')) {
        return {
          'success': false, 
          'message': 'API endpoint không tồn tại hoặc route sai (${response.statusCode})'
        };
      }
      
      final responseBody = jsonDecode(response.body);
      
      // Nếu status code 200, coi như thành công
      if (response.statusCode == 200) {
        return {'success': true, 'message': responseBody['message'] ?? 'Đổi mật khẩu thành công'};
      } else {
        return {'success': false, 'message': responseBody['message'] ?? 'Đổi mật khẩu thất bại'};
      }
    } catch (e) {
      print('Error during changePassword: $e');
      return {'success': false, 'message': 'Có lỗi xảy ra: ${e.toString()}'};
    }
  }

  // Hàm kiểm tra trạng thái server
  Future<bool> checkServerStatus() async {
    print('Attempting to check server status...');
    try {
      // Gọi đến endpoint /status trên server
      // Lưu ý: Endpoint này PHẢI được định nghĩa trên backend Node.js
      final response = await http.get(Uri.parse('$baseUrl/status')); // <-- Thay đổi URL thành /status

      print('Server status response: ${response.statusCode}');
      // Nếu status code là 200 (OK), coi như server đang hoạt động
      if (response.statusCode == 200) {
        try {
          // Có thể parse JSON để kiểm tra thêm nếu backend trả về { status: 'OK' }
          // final data = jsonDecode(response.body);
          // return data['status'] == 'OK';
          return true; // Đủ điều kiện là status code 200
        } catch (e) {
          print('Error decoding status response: $e');
          return false; // Không decode được JSON, coi như lỗi
        }
      } else {
        // Status code không phải 200, coi như lỗi
        print('Server returned non-200 status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      // Lỗi mạng hoặc lỗi khác khi gọi request
      print('Error checking server status: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> register({
  required String username,
  required String email,
  required String fullName,
  required String password,
  String? phone,
  String? address,
  String? dob,
  String? gender,
  }) async {
    print('👉 Register: $email - $baseUrl');
    try {
      final Map<String, dynamic> body = {
        'username': username,
        'email': email,
        'fullName': fullName,
        'password': password,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
        if (dob != null) 'dob': dob,
        if (gender != null) 'gender': gender,
      };
      final response = await http.post(
        Uri.parse('$baseUrl/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      print('Register response status: ${response.statusCode}');
      print('Register response body: ${response.body}');

      Map<String, dynamic> responseBody;
      try {
        responseBody = jsonDecode(response.body);
      } catch (e) {
        print('Error decoding registration response body: $e');
        return {'success': false, 'message': 'Failed to decode response. Raw: ${response.body}'};
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'data': responseBody};
      } else {
        return {
          'success': false,
          'message': responseBody['message']?.toString() ?? 'Registration failed',
          'data': responseBody
        };
      }
    } catch (e, stacktrace) {
      print('Error during registration request: $e');
      print(stacktrace);
      return {'success': false, 'message': 'An error occurred: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    print('Attempting login: Email=$email, BaseUrl=$baseUrl');
    try {
      // ĐẢM BẢO URL Ở ĐÂY ĐÚNG VỚI BACKEND
      final response = await http.post(
        Uri.parse('$baseUrl/login'), // <-- Đảm bảo path '/login' là đúng
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      // ... (phần còn lại của hàm login giữ nguyên) ...
      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final responseBody = jsonDecode(response.body);
          if (responseBody is Map<String, dynamic>) {
            return {'success': true, 'data': responseBody};
          } else {
            print('Login response body is not a JSON map');
            return {'success': false, 'message': 'Received unexpected response format.', 'data': {'raw_response': response.body}};
          }
        } catch (e) {
          print('Error decoding successful login response body: $e');
          return {'success': false, 'message': 'Received unexpected response format from server.', 'data': {'raw_response': response.body}};
        }
      } else {
        print('Login failed with status code: ${response.statusCode}');
        try {
          final responseBody = jsonDecode(response.body);
          if (responseBody is Map<String, dynamic>) {
            return {'success': false, 'message': responseBody['message']?.toString() ?? 'Login failed. Please check your credentials.', 'data': responseBody};
          } else {
            print('Error response body is not a JSON map');
            return {'success': false, 'message': 'Login failed. Server returned an error.', 'data': {'raw_response': response.body}};
          }
        } catch (e) {
          print('Error decoding error response body: $e');
          return {'success': false, 'message': 'Login failed. Server error or invalid credentials.', 'data': {'raw_response': response.body}};
        }
      }
    } catch (e, stacktrace) {
      print('Error during login request: $e');
      print(stacktrace);
      return {'success': false, 'message': 'An error occurred: ${e.toString()}'};
    }
  }
}

    