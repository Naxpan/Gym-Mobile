import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/service.dart';

class ServiceService {
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  // Lấy danh sách tất cả dịch vụ
  Future<List<Service>> getAllServices() async {
    try {
      print('=== FETCHING SERVICES ===');
      print('URL: $baseUrl/services');

      final response = await http.get(
        Uri.parse('$baseUrl/services'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        
        // Check if response is a list or an object with data property
        List<dynamic> servicesJson;
        if (responseData is List) {
          servicesJson = responseData;
        } else if (responseData is Map && responseData['data'] != null) {
          servicesJson = (responseData['data'] as List).cast<Map<String, dynamic>>();
        } else if (responseData is Map && responseData['services'] != null) {
          servicesJson = (responseData['services'] as List).cast<Map<String, dynamic>>();
        } else {
          print('Unexpected response format');
          return [];
        }

        final services = servicesJson
            .map((json) => Service.fromJson(json as Map<String, dynamic>))
            .toList();

        print('✅ Fetched ${services.length} services');
        return services;
      } else {
        print('❌ Failed to fetch services: ${response.statusCode}');
        throw Exception('Failed to load services');
      }
    } catch (e) {
      print('❌ Error in getAllServices: $e');
      rethrow;
    }
  }

  // Lấy chi tiết một dịch vụ
  Future<Service> getServiceById(String id) async {
    try {
      print('=== FETCHING SERVICE DETAIL ===');
      print('URL: $baseUrl/services/$id');

      final response = await http.get(
        Uri.parse('$baseUrl/services/$id'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Handle different response formats
        Map<String, dynamic> serviceJson;
        if (responseData is Map) {
          if (responseData['data'] != null) {
            serviceJson = Map<String, dynamic>.from(responseData['data'] as Map);
          } else if (responseData['service'] != null) {
            serviceJson = Map<String, dynamic>.from(responseData['service'] as Map);
          } else {
            serviceJson = Map<String, dynamic>.from(responseData as Map);
          }
        } else {
          throw Exception('Unexpected response format');
        }

        final service = Service.fromJson(serviceJson);
        print('✅ Fetched service: ${service.name}');
        return service;
      } else {
        print('❌ Failed to fetch service: ${response.statusCode}');
        throw Exception('Failed to load service');
      }
    } catch (e) {
      print('❌ Error in getServiceById: $e');
      rethrow;
    }
  }
}
