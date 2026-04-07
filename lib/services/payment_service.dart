import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../models/cart_item.dart';
import 'enrollment_service.dart';
import 'membership_service.dart';

class PaymentService {
  static final String baseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api/payments'
      : 'http://localhost:5000/api/payments';

  final EnrollmentService _enrollmentService = EnrollmentService();
  final MembershipService _membershipService = MembershipService();

  // BƯỚC 1: Tạo registrations TRƯỚC (ClassEnrollment và/hoặc Membership)
  Future<List<String>> createRegistrations({
    required List<CartItem> cartItems,
    required String userId,
    String? token,
  }) async {
    List<String> registrationIds = [];

    print('\n========================================');
    print('BƯỚC 3: TẠO REGISTRATIONS TRƯỚC');
    print('========================================');

    for (var item in cartItems) {
      print('\n--- Processing item: ${item.name} ---');
      print('Type: ${item.type}');
      
      if (item.type == 'class') {
        // Tạo ClassEnrollment (chỉ enrollment, không tạo payment)
        print('Calling enrollClass...');
        final result = await _enrollmentService.enrollClass(
          userId: userId,
          classId: item.extraId!,
          token: token,
        );
        
        if (result['success'] == true) {
          final enrollmentId = result['enrollment']['_id'];
          registrationIds.add(enrollmentId);
          print('✅ ClassEnrollment created: $enrollmentId');
        } else {
          throw Exception('Không thể tạo enrollment: ${result['error']}');
        }
        
      } else if (item.type == 'membership') {
        // Tạo Membership (chỉ membership, không tạo payment)
        print('Calling createMembership...');
        final result = await _membershipService.createMembership(
          userId: userId,
          planId: item.extraId!,
          duration: item.duration, // Truyền duration từ CartItem
          price: item.amount, // Truyền price từ CartItem
          token: token,
        );
        
        if (result['success'] == true) {
          final membershipId = result['membership']['_id'];
          registrationIds.add(membershipId);
          print('✅ Membership created: $membershipId');
        } else {
          throw Exception('Không thể tạo membership: ${result['error']}');
        }
      }
    }

    print('\n✅ Tổng số registrations: ${registrationIds.length}');
    print('RegistrationIds: $registrationIds');
    print('========================================\n');

    return registrationIds;
  }

  // BƯỚC 2: Tạo Payment record với registrationIds
  Future<Map<String, dynamic>> createPayment({
    required double amount,
    required String method,
    required List<String> registrationIds,
    required String paymentType,
    String? token,
  }) async {
    print('\n========================================');
    print('BƯỚC 5: TẠO PAYMENT RECORD');
    print('========================================');
    print('Amount: $amount');
    print('Method: $method');
    print('PaymentType: $paymentType');
    print('RegistrationIds: $registrationIds');

    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final body = jsonEncode({
        'amount': amount,
        'method': method,
        'registrationIds': registrationIds,
        'paymentType': paymentType,
      });

      print('Request URL: $baseUrl');
      print('Request body: $body');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: headers,
        body: body,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        print('✅ Payment created successfully!');
        print('========================================\n');
        
        return {
          'success': true,
          'message': 'Tạo payment thành công',
          'payment': responseData['payment'] ?? responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Không thể tạo payment');
      }
    } catch (e) {
      print('❌ Error creating payment: $e');
      print('========================================\n');
      rethrow;
    }
  }

  // Phương thức cũ - giữ lại để tương thích ngược
  static Future<Map<String, dynamic>> createPaymentOld({
    required String userId,
    required int amount,
    required String serviceType, // 'membership' hoặc 'class'
    required String serviceId,   // id của gói hoặc lớp học
    required String method,      // phương thức thanh toán
  }) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user': userId,
        'amount': amount,
        'serviceType': serviceType,
        'serviceId': serviceId,
        'method': method,
      }),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception('Tạo giao dịch thất bại: ${res.body}');
    }
  }

  // Lấy lịch sử thanh toán của user
  static Future<List<Map<String, dynamic>>> getUserPayments(String userId) async {
    final url = '$baseUrl/user/$userId';
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      if (body is List) return List<Map<String, dynamic>>.from(body);
      if (body is Map && body['data'] is List) return List<Map<String, dynamic>>.from(body['data']);
      return [];
    } else {
      throw Exception('Lấy lịch sử thanh toán thất bại: ${res.body}');
    }
  }

  // Lấy chi tiết giao dịch
  static Future<Map<String, dynamic>> getPaymentDetail(String paymentId) async {
    final url = '$baseUrl/$paymentId';
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lấy chi tiết giao dịch thất bại: ${res.body}');
    }
  }
}
