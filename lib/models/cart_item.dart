class CartItem {
  final String id;
  final String name;
  final String type;
  final String? description;
  final String? extraId;
  final String? instructorName;
  final String? startDate;
  final String? endDate;
  final double amount;
  final int? duration; // Duration in days (for membership)
  int quantity;
  bool isPending; // Đánh dấu lớp đã đăng ký nhưng chưa thanh toán
  bool isSelected; // Đánh dấu lớp được chọn để thanh toán

  CartItem({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    this.extraId,
    this.instructorName,
    this.startDate,
    this.endDate,
    required this.amount,
    this.duration,
    this.quantity = 1,
    this.isPending = false,
    this.isSelected = true, // Mặc định được chọn khi thêm vào giỏ
  });

  // Add a copyWith method for easy updates
  CartItem copyWith({
    int? quantity,
    bool? isPending,
    bool? isSelected,
  }) {
    return CartItem(
      id: id,
      name: name,
      type: type,
      description: description,
      extraId: extraId,
      instructorName: instructorName,
      startDate: startDate,
      endDate: endDate,
      amount: amount,
      duration: duration,
      quantity: quantity ?? this.quantity,
      isPending: isPending ?? this.isPending,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
