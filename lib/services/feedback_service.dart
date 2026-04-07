import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_endpoints.dart';
import '../models/feedback.dart';

class FeedbackService {
  // Lấy danh sách feedback
  Future<List<FeedbackModel>> fetchFeedbacks() async {
    try {
      final url = Uri.parse('${ApiEndpoints.baseUrl}/feedback');
      
      print('=== FETCHING FEEDBACKS ===');
      print('URL: $url');
      
      final response = await http.get(url);
      
      print('Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Response type: ${responseData.runtimeType}');
        
        List<dynamic> data;
        
        // Check if response is an object with feedbacks array or direct array
        if (responseData is Map<String, dynamic>) {
          print('Response is Map, looking for array...');
          // Try common keys
          if (responseData.containsKey('feedbacks')) {
            data = responseData['feedbacks'] as List<dynamic>;
            print('Found feedbacks array with ${data.length} items');
          } else if (responseData.containsKey('data')) {
            data = responseData['data'] as List<dynamic>;
            print('Found data array with ${data.length} items');
          } else if (responseData.containsKey('results')) {
            data = responseData['results'] as List<dynamic>;
            print('Found results array with ${data.length} items');
          } else {
            print('No array found in response, keys: ${responseData.keys}');
            return [];
          }
        } else if (responseData is List<dynamic>) {
          print('Response is direct array');
          data = responseData;
        } else {
          print('Unknown response format');
          return [];
        }
        
        print('✅ Parsing ${data.length} feedbacks');
        
        // In ra sample JSON để debug
        if (data.isNotEmpty) {
          print('Sample feedback JSON: ${json.encode(data[0])}');
        }
        
        try {
          final feedbacks = data.map((json) => FeedbackModel.fromJson(json)).toList();
          print('✅ Converted to ${feedbacks.length} FeedbackModel objects');
          
          return feedbacks;
        } catch (e, stackTrace) {
          print('❌ Error parsing feedbacks: $e');
          print('Stack trace: $stackTrace');
          return [];
        }
      } else {
        print('❌ Failed with status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Error fetching feedbacks: $e');
      return [];
    }
  }
}
