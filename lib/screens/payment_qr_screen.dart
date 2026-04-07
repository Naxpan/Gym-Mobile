import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/class_enrollment.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/payment_service.dart';

class PaymentQRScreen extends StatefulWidget {
  final double amount;

  const PaymentQRScreen({
    Key? key,
    required this.amount,
  }) : super(key: key);

  @override
  State<PaymentQRScreen> createState() => _PaymentQRScreenState();
}

class _PaymentQRScreenState extends State<PaymentQRScreen> {
  int _timeLeft = 180; // 180 seconds = 3 minutes
  Timer? _timer;
  
  // BƯỚC 3: Lưu registrationIds sau khi tạo
  List<String> _registrationIds = [];
  bool _registrationsCreated = false;
  bool _isCreatingRegistrations = false;

  @override
  void initState() {
    super.initState();
    startTimer();
    // Tạo registrations ngay khi màn hình load
    _createRegistrationsOnInit();
  }

  // BƯỚC 3: Tạo registrations NGAY KHI VÀO SCREEN
  Future<void> _createRegistrationsOnInit() async {
    if (_isCreatingRegistrations || _registrationsCreated) return;
    
    setState(() {
      _isCreatingRegistrations = true;
    });

    try {
      print('\n========================================');
      print('BƯỚC 3: TẠO REGISTRATIONS KHI VÀO PAYMENT SCREEN');
      print('========================================\n');

      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final paymentService = PaymentService();

      if (authProvider.user?.id == null || authProvider.token == null) {
        throw Exception('Vui lòng đăng nhập lại');
      }

      if (cartProvider.items.isEmpty) {
        throw Exception('Giỏ hàng trống');
      }

      // Tạo registrations
      final registrationIds = await paymentService.createRegistrations(
        cartItems: cartProvider.items.values.toList(),
        userId: authProvider.user!.id,
        token: authProvider.token,
      );

      setState(() {
        _registrationIds = registrationIds;
        _registrationsCreated = true;
        _isCreatingRegistrations = false;
      });

      print('✅ Registrations created: $_registrationIds');
      
    } catch (e) {
      print('❌ Error creating registrations: $e');
      setState(() {
        _isCreatingRegistrations = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer?.cancel();
        Navigator.of(context).pop(); // Close screen when timer ends
      }
    });
  }

  String get timeLeftString {
    int minutes = _timeLeft ~/ 60;
    int seconds = _timeLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Helper method: Xác định paymentType
  String _determinePaymentType(CartProvider cartProvider) {
    bool hasClass = cartProvider.items.values.any((item) => item.type == 'class');
    bool hasMembership = cartProvider.items.values.any((item) => item.type == 'membership');

    if (hasClass && hasMembership) {
      return 'membership_and_class';
    } else if (hasClass) {
      return 'class';
    } else {
      return 'membership';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Thanh toán QR'),
        backgroundColor: mainVintage,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hiển thị loading khi đang tạo registrations
              if (_isCreatingRegistrations) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                Text(
                  'Đang xử lý đăng ký...',
                  style: TextStyle(
                    fontSize: 16,
                    color: mainVintage,
                  ),
                ),
                const SizedBox(height: 40),
              ],
              
              Text(
                'Quét mã để thanh toán',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: mainVintage,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Thời gian còn lại: $timeLeftString',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: QrImageView(
                              data: 'QRGD00010325987901', // Số tài khoản
                              version: QrVersions.auto,
                              size: 200.0,
                              backgroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Logo Vietcombank và tên
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.account_balance,
                                    color: Colors.green,
                                    size: 24,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Vietcombank',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B5E20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Thông tin tài khoản
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                _buildInfoRow(
                                  label: 'Chủ tài khoản',
                                  value: 'PHẠM NGỌC MẪN',
                                  isBold: true,
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  label: 'Số tài khoản',
                                  value: 'QRGD00010325987901',
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  label: 'Chi nhánh',
                                  value: 'Trụ sở CN Bà Rịa',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Số tiền: ',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[700],
                          ),
                        ),
                        Text(
                          '${widget.amount.toStringAsFixed(0)} VNĐ',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: mainVintage,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isCreatingRegistrations || !_registrationsCreated
                          ? null // Disable nếu đang tạo registrations
                          : () async {
                              // BƯỚC 5: USER BẤM "ĐÃ CHUYỂN KHOẢN" → TẠO PAYMENT
                              try {
                                print('\n========================================');
                                print('BƯỚC 5: USER XÁC NHẬN ĐÃ CHUYỂN KHOẢN');
                                print('========================================\n');

                                final cartProvider = Provider.of<CartProvider>(context, listen: false);
                                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                                final paymentService = PaymentService();

                                // Xác định paymentType
                                String paymentType = _determinePaymentType(cartProvider);
                                
                                print('PaymentType: $paymentType');
                                print('Amount: ${widget.amount}');
                                print('RegistrationIds: $_registrationIds');

                                // Tạo Payment record
                                final result = await paymentService.createPayment(
                                  amount: widget.amount,
                                  method: 'Chuyển khoản',
                                  registrationIds: _registrationIds,
                                  paymentType: paymentType,
                                  token: authProvider.token,
                                );

                                if (result['success'] == true) {
                                  // Xóa giỏ hàng
                                  cartProvider.clearCart();

                                  if (mounted) {
                                    // Quay về màn hình chính
                                    Navigator.of(context).popUntil((route) => route.isFirst);

                                    // Hiển thị thông báo thành công
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            const Icon(Icons.check_circle, color: Colors.white),
                                            const SizedBox(width: 8),
                                            const Expanded(
                                              child: Text(
                                                'Đăng ký thành công! Vui lòng chờ admin xác nhận thanh toán.',
                                                style: TextStyle(color: Colors.white),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: Colors.green,
                                        duration: const Duration(seconds: 3),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                } else {
                                  throw Exception(result['error'] ?? 'Không thể tạo payment');
                                }
                              } catch (e) {
                                print('❌ Lỗi khi tạo payment: $e');
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(Icons.error_outline, color: Colors.white),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Có lỗi xảy ra: ${e.toString()}',
                                              style: const TextStyle(color: Colors.white),
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 3),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            },
                      child: _isCreatingRegistrations
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Đã chuyển khoản',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(false); // Return false for payment cancelled
                      },
                      child: const Text(
                        'Hủy',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}