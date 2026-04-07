import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import '../models/class.dart';

class ClassService {
  static final String baseUrl = kDebugMode
      ? 'http://10.0.2.2:5000/api/classes'
      : 'http://localhost:5000/api/classes';

  // GET /api/classes
  static Future<List<GymClass>> fetchClasses() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      print('fetchClasses raw body: $body');
      List<dynamic> list;
      if (body is List) {
        list = body;
      } else if (body is Map && body['data'] is List) {
        list = body['data'];
      } else if (body is Map && body['classes'] is List) {
        list = body['classes'];
      } else {
        list = [];
      }
      print('fetchClasses list: $list');
      return list.whereType<Map<String, dynamic>>().map((e) => GymClass.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load classes: ${res.statusCode}');
    }
  }

  // GET enrollments của user hiện tại
  // Trả về tất cả lớp đã đăng ký (bao gồm cả chưa thanh toán)
  static Future<List<GymClass>> fetchRegisteredClasses({String? token}) async {
    // Thử nhiều endpoints có thể có
    final endpoints = [
      'http://10.0.2.2:5000/api/enrollments/my-enrollments',
      'http://10.0.2.2:5000/api/enrollments/user',
      'http://10.0.2.2:5000/api/classes/my-classes',
      'http://10.0.2.2:5000/api/classes/user/enrolled',
    ];
    
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    
    print('=== FETCH REGISTERED CLASSES DEBUG ===');
    
    // Thử từng endpoint
    for (var url in endpoints) {
      try {
        print('\nTrying URL: $url');
        print('Headers: $headers');
        
        final res = await http.get(Uri.parse(url), headers: headers);
        
        print('Response status: ${res.statusCode}');
        
        if (res.statusCode == 200) {
          print('✅ SUCCESS! Using endpoint: $url');
          print('Response body: ${res.body}');
          
          final body = jsonDecode(res.body);
          List<dynamic> list;
          
          // Backend có thể trả về nhiều format khác nhau
          if (body is List) {
            list = body;
          } else if (body is Map && body['data'] is List) {
            list = body['data'];
          } else if (body is Map && body['classes'] is List) {
            list = body['classes'];
          } else if (body is Map && body['enrollments'] is List) {
            list = body['enrollments'];
          } else {
            list = [];
          }
          
          print('Parsed list count: ${list.length}');
          
          // Parse từng item
          List<GymClass> classes = [];
          for (var item in list) {
            if (item is Map<String, dynamic>) {
              try {
                // Chỉ lấy enrollment có status 'active' (đã được admin chấp thuận hoặc đang chờ)
                // Bỏ qua enrollment bị cancel hoặc reject
                final enrollmentStatus = item['status'] as String?;
                if (enrollmentStatus == 'cancelled' || enrollmentStatus == 'rejected') {
                  print('⚠️  Skipping cancelled/rejected enrollment');
                  continue;
                }
                
                // Nếu có class nested (enrollment format)
                if (item['class'] != null) {
                  final classData = item['class'] as Map<String, dynamic>;
                  // Thêm paymentStatus vào classData
                  classData['enrollmentPaymentStatus'] = item['paymentStatus'] ?? false;
                  
                  // Class object không có createdAt/updatedAt, lấy từ enrollment
                  if (classData['createdAt'] == null && item['createdAt'] != null) {
                    classData['createdAt'] = item['createdAt'];
                  }
                  if (classData['updatedAt'] == null && item['updatedAt'] != null) {
                    classData['updatedAt'] = item['updatedAt'];
                  }
                  
                  classes.add(GymClass.fromJson(classData));
                  print('✅ Parsed class: ${classData['className']} - paymentStatus: ${item['paymentStatus']} - status: ${enrollmentStatus}');
                } else {
                  // Format cũ: class trực tiếp
                  classes.add(GymClass.fromJson(item));
                  print('✅ Parsed class (old format)');
                }
              } catch (e, stackTrace) {
                print('❌ Error parsing class: $e');
                print('Stack trace: $stackTrace');
              }
            }
          }
          
          print('Total classes parsed: ${classes.length}');
          return classes;
        } else {
          print('❌ Failed with status: ${res.statusCode}');
        }
      } catch (e) {
        print('❌ Error with endpoint $url: $e');
        continue; // Thử endpoint tiếp theo
      }
    }
    
    // Nếu tất cả endpoints đều fail
    print('❌ All endpoints failed!');
    throw Exception('No working endpoint found for registered classes');
  }
  
  // GET classes của trainer (chỉ lớp mà trainer phụ trách)
  // Lọc theo tên trainer vì backend chỉ trả về instructorName
  static Future<List<GymClass>> fetchTrainerClasses({required String trainerName, String? token}) async {
    print('=== FETCH TRAINER CLASSES ===');
    print('Trainer name to match: $trainerName');
    
    try {
      // Bước 1: Lấy tất cả các lớp từ backend
      final allClasses = await fetchClasses();
      print('Total classes from backend: ${allClasses.length}');
      
      // Bước 2: Lọc các lớp theo tên trainer
      final trainerClasses = allClasses.where((gymClass) {
        final instructorName = gymClass.instructorName?.toLowerCase().trim() ?? '';
        final searchName = trainerName.toLowerCase().trim();
        
        // So sánh tên
        final isMatch = instructorName.contains(searchName) || instructorName == searchName;
        
        return isMatch;
      }).toList();
      
      print('Found ${trainerClasses.length} classes for trainer "$trainerName"');
      
      return trainerClasses;
    } catch (e) {
      print('Error fetching trainer classes: $e');
      return [];
    }
  }
}

