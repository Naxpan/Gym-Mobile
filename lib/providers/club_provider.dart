import 'package:flutter/material.dart';
import '../models/club.dart';
import '../services/club_service.dart';

class ClubProvider extends ChangeNotifier {
	final ClubService _clubService = ClubService();
	List<Club> _clubs = [];
	bool _loading = false;
	String? _error;

	List<Club> get clubs => _clubs;
	bool get loading => _loading;
	String? get error => _error;

	Future<void> fetchClubs() async {
		_loading = true;
		_error = null;
		notifyListeners();
		try {
			_clubs = await _clubService.fetchClubs();
		} catch (e) {
			_error = e.toString();
		}
		_loading = false;
		notifyListeners();
	}
}
