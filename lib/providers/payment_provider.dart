import 'package:flutter/material.dart';
import '../models/payment.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  List<Payment> _payments = [];
  List<Payment> get payments => _payments;
  bool loading = false;

  Future<void> fetchUserPayments(String userId) async {
    loading = true;
    notifyListeners();
    try {
      final data = await PaymentService.getUserPayments(userId);
      _payments = data.map((e) => Payment.fromJson(e)).toList();
    } catch (e) {
      _payments = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
