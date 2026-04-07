import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/class_enrollment.dart';
import '../models/payment.dart';
import '../constants/api_endpoints.dart';
import '../constants/enrollment_constants.dart';

class EnrollmentService {
  // URL của API endpoint
  final String baseUrl = 'http://10.0.2.2:5000/api'; // Localhost cho Android emulator với port 5000
  
  // Headers cho API requests
  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Đăng ký lớp học (tạo enrollment với status pending)
  Future<Map<String, dynamic>> enrollClass({
    required String userId,
    required String classId,
    String? token,
  }) async {
    try {
      print('=== ENROLL CLASS ===');
      print('URL: $baseUrl/classes/enroll');
      print('User ID: $userId');
      print('Class ID: $classId');

      final response = await http.post(
        Uri.parse('$baseUrl/classes/enroll'),
        headers: _headers(token),
        body: jsonEncode({
          'userId': userId,
          'classId': classId,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        return {
          'success': true,
          'message': responseData['message'] ?? 'Đăng ký thành công!',
          'enrollment': responseData['enrollment'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': errorData['message'] ?? 'Đăng ký thất bại',
        };
      }
    } catch (e) {
      print('Error in enrollClass: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Tạo đăng ký lớp học mới (với trạng thái chờ duyệt)
  Future<ClassEnrollment> createEnrollment(ClassEnrollment enrollment) async {
    try {
      // Tạo payload với format phù hợp
      final payload = {
        'userId': enrollment.userId,
        'classId': enrollment.classId,
        'status': 'pending',
        'paymentStatus': false,
        'enrollmentDate': DateTime.now().toIso8601String(),
      };

      print('Creating enrollment with data: $payload');
      print('Sending request to: $baseUrl/enrollments');

      final response = await http.post(
        Uri.parse('$baseUrl/enrollments'),
        headers: {
          'Content-Type': 'application/json',
          // TODO: Thêm authorization header khi có token
          // 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true || responseData['status'] == 'success') {
          return ClassEnrollment.fromJson(
            responseData['data'] ?? responseData
          );
        } else {
          throw Exception(responseData['message'] ?? 'Failed to create enrollment');
        }
      } else {
        // Try to parse error message from response
        String errorMessage;
        try {
          final errorData = jsonDecode(response.body);
          errorMessage = errorData['message'] ?? errorData['error'] ?? 'Unknown error';
        } catch (e) {
          errorMessage = 'Failed to create enrollment: ${response.statusCode}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Error in createEnrollment: $e');
      throw Exception('Error creating enrollment: $e');
    }
  }

  // Lấy danh sách đăng ký của user
  Future<List<ClassEnrollment>> getUserEnrollments(String userId, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/classes/user/$userId'),
        headers: _headers(token),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final List<dynamic> enrollments = responseData['data'] ?? [];
        return enrollments.map((json) => ClassEnrollment.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get user enrollments: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting user enrollments: $e');
      return [];
    }
  }

  // Lấy chi tiết đăng ký
  Future<ClassEnrollment?> getEnrollmentDetails(String enrollmentId, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/classes/enrollment/$enrollmentId'),
        headers: _headers(token),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return ClassEnrollment.fromJson(responseData['data']);
      } else {
        throw Exception('Failed to get enrollment details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting enrollment details: $e');
      return null;
    }
  }

  // Cập nhật trạng thái đăng ký
  Future<ClassEnrollment> updateEnrollmentStatus(
    String enrollmentId,
    String status, {
    bool? paymentStatus,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/enrollments/$enrollmentId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'status': status,
          if (paymentStatus != null) 'paymentStatus': paymentStatus,
        }),
      );

      if (response.statusCode == 200) {
        return ClassEnrollment.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update enrollment: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating enrollment: $e');
    }
  }

  // Kiểm tra xem user đã đăng ký lớp học này chưa
  Future<bool> checkEnrollmentExists({
    required String userId,
    required String classId,
    String? token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/classes/check-enrollment?userId=$userId&classId=$classId'),
        headers: _headers(token),
      );

      print('Check enrollment - Status: ${response.statusCode}');
      print('Check enrollment - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['enrolled'] == true || responseData['exists'] == true;
      }
      return false;
    } catch (e) {
      print('Error checking enrollment: $e');
      return false;
    }
  }

  // Tạo payment record sau khi đăng ký
  Future<Map<String, dynamic>> createPayment({
    required String enrollmentId,
    required double amount,
    required String method,
    String? token,
  }) async {
    try {
      print('=== CREATE PAYMENT (ATTEMPT 1) ===');
      print('URL: $baseUrl/payments');
      
      // Thử format 1: registrationIds array
      final payload1 = {
        'registrationIds': [enrollmentId],
        'amount': amount,
        'method': method,
        'paymentType': 'class',
      };
      print('Payload 1: $payload1');

      var response = await http.post(
        Uri.parse('$baseUrl/payments'),
        headers: _headers(token),
        body: jsonEncode(payload1),
      );

      print('Response 1 - Status: ${response.statusCode}');
      print('Response 1 - Body: ${response.body}');

      // Nếu thành công
      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Tạo payment thành công',
          'payment': responseData['payment'] ?? responseData['data'],
        };
      }

      // Nếu lỗi, thử format 2: enrollmentId single
      print('\n=== CREATE PAYMENT (ATTEMPT 2) ===');
      final payload2 = {
        'enrollmentId': enrollmentId,
        'amount': amount,
        'method': method,
        'type': 'class',
      };
      print('Payload 2: $payload2');

      response = await http.post(
        Uri.parse('$baseUrl/payments'),
        headers: _headers(token),
        body: jsonEncode(payload2),
      );

      print('Response 2 - Status: ${response.statusCode}');
      print('Response 2 - Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Tạo payment thành công',
          'payment': responseData['payment'] ?? responseData['data'],
        };
      }

      // Nếu vẫn lỗi, thử format 3: method khác
      print('\n=== CREATE PAYMENT (ATTEMPT 3) ===');
      final payload3 = {
        'registrationIds': [enrollmentId],
        'amount': amount,
        'paymentMethod': 'transfer', // Thử field và value khác
        'type': 'class_enrollment',
      };
      print('Payload 3: $payload3');

      response = await http.post(
        Uri.parse('$baseUrl/payments'),
        headers: _headers(token),
        body: jsonEncode(payload3),
      );

      print('Response 3 - Status: ${response.statusCode}');
      print('Response 3 - Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Tạo payment thành công',
          'payment': responseData['payment'] ?? responseData['data'],
        };
      }

      // Tất cả đều thất bại
      final errorData = jsonDecode(response.body);
      return {
        'success': false,
        'error': errorData['message'] ?? 'Tất cả payload format đều thất bại',
      };
    } catch (e) {
      print('Error in createPayment: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Flow đầy đủ: Đăng ký lớp học + Tạo payment
  Future<Map<String, dynamic>> enrollClassWithPayment({
    required String userId,
    required String classId,
    required double amount,
    required String paymentMethod,
    String? token,
    bool skipPayment = false, // Flag để bỏ qua tạo payment nếu backend chưa ready
  }) async {
    try {
      print('\n========================================');
      print('FLOW: ENROLL CLASS + CREATE PAYMENT');
      print('========================================\n');

      // BƯỚC 1: Đăng ký lớp học (tạo enrollment)
      print('STEP 1: Enrolling in class...');
      final enrollResult = await enrollClass(
        userId: userId,
        classId: classId,
        token: token,
      );

      if (!enrollResult['success']) {
        print('❌ Enrollment failed: ${enrollResult['error']}');
        return {
          'success': false,
          'error': enrollResult['error'],
          'step': 'enrollment',
        };
      }

      print('✅ Enrollment successful!');
      final enrollment = enrollResult['enrollment'];
      final enrollmentId = enrollment['_id'] ?? enrollment['id'];

      if (enrollmentId == null) {
        print('❌ No enrollment ID in response');
        return {
          'success': false,
          'error': 'Không lấy được enrollment ID',
          'step': 'enrollment',
        };
      }

      // BƯỚC 2: Tạo payment (nếu backend hỗ trợ và không skip)
      if (skipPayment) {
        print('\n⚠️  Skipping payment creation (backend not ready)');
        print('\n========================================');
        print('SUCCESS: Enrollment created (Payment skipped)');
        print('========================================\n');
        
        return {
          'success': true,
          'message': 'Đăng ký thành công! Vui lòng chờ admin xác nhận.',
          'enrollment': enrollment,
          'payment': null,
        };
      }

      print('\nSTEP 2: Creating payment...');
      final paymentResult = await createPayment(
        enrollmentId: enrollmentId,
        amount: amount,
        method: paymentMethod,
        token: token,
      );

      if (paymentResult['success']) {
        print('✅ Payment created successfully!');
        print('\n========================================');
        print('SUCCESS: Enrollment + Payment created');
        print('========================================\n');
        
        return {
          'success': true,
          'message': 'Đăng ký và tạo payment thành công! Vui lòng chờ admin xác nhận.',
          'enrollment': enrollment,
          'payment': paymentResult['payment'],
        };
      } else {
        print('⚠️  Payment creation failed: ${paymentResult['error']}');
        print('\n========================================');
        print('PARTIAL SUCCESS: Enrollment created, payment failed');
        print('========================================\n');
        
        return {
          'success': true, // Enrollment thành công là chính
          'message': 'Đăng ký thành công! Vui lòng chờ admin xác nhận.',
          'enrollment': enrollment,
          'payment': null,
          'paymentError': paymentResult['error'],
        };
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
      return {
        'success': false,
        'error': 'Lỗi không mong muốn: $e',
      };
    }
  }
}