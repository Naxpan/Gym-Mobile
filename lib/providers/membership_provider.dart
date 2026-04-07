import 'package:flutter/material.dart';
import '../models/membership.dart';
import '../services/membership_service.dart';

class MembershipProvider extends ChangeNotifier {
  List<Membership> _plans = [];
  bool _loading = false;
  String? _error;

  List<Membership> get plans => _plans;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchPlans() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _plans = await MembershipService().fetchMembershipPlans();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }
}
