import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/club.dart';

class ClubService {
	static final String baseUrl = kDebugMode
			? 'http://10.0.2.2:5000/api/clubs'
			: 'http://localhost:5000/api/clubs';

	Future<List<Club>> fetchClubs() async {
		final response = await http.get(Uri.parse(baseUrl));
		if (response.statusCode == 200) {
			final List<dynamic> data = json.decode(response.body);
			return data.map((json) => Club.fromJson(json)).toList();
		} else {
			throw Exception('Failed to load clubs');
		}
	}
}
