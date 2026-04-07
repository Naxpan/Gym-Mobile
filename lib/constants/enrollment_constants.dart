class EnrollmentStatus {
  static const String pending = 'pending';    // Chờ xác nhận
  static const String enrolled = 'enrolled';   // Đã đăng ký, chờ xác nhận thanh toán
  static const String confirmed = 'confirmed'; // Đã xác nhận thanh toán
  static const String cancelled = 'cancelled'; // Đã hủy
}

class PaymentStatus {
  static const String pending = 'pending';      // Chờ thanh toán/xác nhận
  static const String confirmed = 'confirmed';  // Đã xác nhận thanh toán
  static const String failed = 'failed';        // Thanh toán thất bại
  static const String cancelled = 'cancelled';  // Đã hủy thanh toán
}