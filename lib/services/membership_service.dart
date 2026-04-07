import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kDebugMode;
import '../models/membership.dart';

class MembershipService {
  static final String baseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api/memberships'
      : 'http://localhost:5000/api/memberships';

  static final String apiBaseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api'
      : 'http://localhost:5000/api';

  // Headers cho API requests
  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Fetch membership của user hiện tại từ user profile
  Future<Map<String, dynamic>> fetchUserMembership(String? token, String userId) async {
    try {
      // Method 1: Thử endpoint user-specific trước (theo pattern attendance API)
      print('Method 1: Trying user-specific membership endpoint...');
      print('User ID: $userId');
      
      var response = await http.get(
        Uri.parse('$apiBaseUrl/memberships/user/$userId'),
        headers: _headers(token),
      );
      
      print('User-specific membership response: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        // Xử lý response format khác nhau
        var membershipData;
        if (decoded['membership'] != null) {
          membershipData = decoded['membership'];
        } else if (decoded['data'] != null) {
          membershipData = decoded['data'];
        } else if (decoded is Map && decoded.containsKey('_id')) {
          membershipData = decoded;
        }
        
        print('Membership from user-specific endpoint: $membershipData');
        
        if (membershipData != null && membershipData is Map<String, dynamic> && membershipData.isNotEmpty) {
          return {
            'success': true,
            'membership': membershipData,
          };
        }
      } else if (response.statusCode == 404) {
        print('ℹ️ User has no membership (404 - normal for users without membership)');
        return {
          'success': true,
          'membership': null,
        };
      }
      
      // Method 2: Fallback - Lấy từ user profile
      print('\nMethod 2: Fallback - Fetching user profile to get membership...');
      
      response = await http.get(
        Uri.parse('$apiBaseUrl/users/$userId'),
        headers: _headers(token),
      );
      
      print('Fetch user profile response: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final userData = decoded['user'] ?? decoded['data'] ?? decoded;
        var membershipData = userData['membership'];
        
        print('Membership from user profile: $membershipData');
        
        // Nếu membership là string (ID reference), thử lấy membership trực tiếp
        if (membershipData is String) {
          print('Membership is a reference ID, fetching full membership...');
          final membershipId = membershipData;
          
          // Thử endpoint user-specific trước
          response = await http.get(
            Uri.parse('$apiBaseUrl/memberships/user/$userId/$membershipId'),
            headers: _headers(token),
          );
          
          if (response.statusCode != 200) {
            // Fallback sang endpoint admin (có thể bị 403)
            response = await http.get(
              Uri.parse('$baseUrl/$membershipId'),
              headers: _headers(token),
            );
          }
          
          print('Fetch membership by ID response: ${response.statusCode}');
          print('Response body: ${response.body}');
          
          if (response.statusCode == 200) {
            final membershipDecoded = jsonDecode(response.body);
            membershipData = membershipDecoded['membership'] ?? membershipDecoded['data'] ?? membershipDecoded;
          }
        }
        
        if (membershipData != null && membershipData is Map<String, dynamic> && membershipData.isNotEmpty) {
          return {
            'success': true,
            'membership': membershipData,
          };
        }
      }
      
      print('ℹ️ No membership found for user - user may not have an active membership');
      return {
        'success': true,
        'membership': null,
      };
    } catch (e) {
      print('Error fetching user membership: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<List<Membership>> fetchMembershipPlans() async {
    final response = await http.get(Uri.parse(baseUrl), headers: {'Content-Type': 'application/json'});
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      List<dynamic> data;
      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map && decoded['data'] is List) {
        data = decoded['data'];
      } else {
        throw Exception('Unexpected response format');
      }
      return data.map((e) => Membership.fromJson(e)).toList();
    } else {
      throw Exception('Lỗi lấy danh sách gói: ${response.statusCode}');
    }
  }

  // BƯỚC 3B: Tạo Membership (CHỈ TẠO MEMBERSHIP, KHÔNG TẠO PAYMENT)
  // Theo tài liệu LUONG_XU_LY_THANH_TOAN.md
  Future<Map<String, dynamic>> createMembership({
    required String userId,
    required String planId,
    int? duration, // Duration in days
    double? price, // Price of the membership
    String? token,
  }) async {
    try {
      print('\n=== CREATE MEMBERSHIP (NO PAYMENT) ===');
      print('URL: $baseUrl');
      print('User ID: $userId');
      print('Plan ID: $planId');
      print('Duration: $duration days');
      print('Price: $price');

      // Tính toán startDate và endDate
      final DateTime startDate = DateTime.now();
      final DateTime endDate = startDate.add(Duration(days: duration ?? 30)); // Default 30 days

      print('Start Date: ${startDate.toIso8601String()}');
      print('End Date: ${endDate.toIso8601String()}');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(token),
        body: jsonEncode({
          'userId': userId,
          'type': planId,
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
          'price': price ?? 0, // Gửi price lên backend
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        return {
          'success': true,
          'message': responseData['message'] ?? 'Tạo membership thành công!',
          'membership': responseData['membership'] ?? responseData['data'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Không thể tạo membership',
        };
      }
    } catch (e) {
      print('❌ Error creating membership: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Flow đơn giản: Tạo payment trực tiếp cho membership (GIỮ LẠI ĐỂ TƯƠNG THÍCH)
  // Backend sẽ xử lý tạo registration khi admin xác nhận
  Future<Map<String, dynamic>> enrollMembershipWithPayment({
    required String userId,
    required String planId,
    required double amount,
    required String paymentMethod,
    String? token,
    bool skipPayment = false,
  }) async {
    try {
      print('\n========================================');
      print('FLOW: CREATE PAYMENT FOR MEMBERSHIP (SIMPLIFIED)');
      print('========================================\n');

      print('Creating payment directly without registration...');
      print('User ID: $userId');
      print('Plan ID: $planId');
      print('Amount: $amount');
      
      // Tạo payment trực tiếp - Backend sẽ xử lý registration sau
      final paymentPayload = {
        'userId': userId,
        'amount': amount.toInt(),
        'method': paymentMethod,
        'type': 'membership',
        'status': 'pending',
        'membershipPlanId': planId, // Thông tin plan để backend biết
        'note': 'Membership: $planId', // Ghi chú để admin biết
      };
      
      print('Payment Payload: $paymentPayload');

      final response = await http.post(
        Uri.parse('$apiBaseUrl/payments'),
        headers: _headers(token),
        body: jsonEncode(paymentPayload),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        print('✅ Payment created successfully!');
        print('\n========================================');
        print('SUCCESS: Payment created (pending admin approval)');
        print('========================================\n');
        
        return {
          'success': true,
          'message': 'Đăng ký thành công! Admin sẽ xác nhận thanh toán và kích hoạt gói thành viên.',
          'payment': responseData['payment'] ?? responseData['data'] ?? responseData,
        };
      } else {
        try {
          final errorData = jsonDecode(response.body);
          print('❌ Payment failed: ${errorData['message']}');
          
          return {
            'success': false,
            'error': errorData['message'] ?? 'Không thể tạo thanh toán',
          };
        } catch (e) {
          print('❌ Payment failed: ${response.body}');
          return {
            'success': false,
            'error': 'Không thể tạo thanh toán. Vui lòng thử lại sau.',
          };
        }
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
      return {
        'success': false,
        'error': 'Lỗi kết nối. Vui lòng kiểm tra mạng và thử lại.',
      };
    }
  }
}
