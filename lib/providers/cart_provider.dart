import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';

class CartProvider with ChangeNotifier {
  // Use a Map where the key is the item ID and the value is the CartItem
  Map<String, CartItem> _items = {};

  Map<String, CartItem> get items {
    return {..._items}; // Return a copy to prevent external modification
  }

  // Get total number of items in cart
  int get itemCount {
    return _items.length;
  }

  // Calculate total amount considering quantity
  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      // Ensure amount is not null and multiply by quantity
      total += (cartItem.amount ?? 0.0) * cartItem.quantity;
    });
    return total;
  }

  // Tính tổng tiền cho các items được chọn
  double get selectedTotalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      if (cartItem.isSelected) {
        total += (cartItem.amount ?? 0.0) * cartItem.quantity;
      }
    });
    return total;
  }

  // Lấy danh sách items được chọn
  List<CartItem> get selectedItems {
    return _items.values.where((item) => item.isSelected).toList();
  }

  // Kiểm tra có items nào được chọn không
  bool get hasSelectedItems {
    return _items.values.any((item) => item.isSelected);
  }

  // Đếm số lượng items được chọn
  int get selectedItemCount {
    return _items.values.where((item) => item.isSelected).length;
  }

  // Method to add item or increment quantity if already present (except for classes)
  void addItemToCart(
      String productId,
      String name,
      String type,
      double price,
      {
        String? description,
        String? extraId,
        String? instructorName,
        String? startDate,
        String? endDate,
        int? duration, // Duration for membership (in days)
      }
      ) {
    // Nếu là lớp học và đã tồn tại trong giỏ hàng, không thêm nữa
    if (type == 'class' && _items.containsKey(productId)) {
      return;
    }
    
    // Nếu không phải lớp học và đã tồn tại, tăng số lượng
    if (!type.contains('class') && _items.containsKey(productId)) {
      updateQuantity(productId, _items[productId]!.quantity + 1);
    } else {
      // If item is new, add it with quantity 1
      _items.putIfAbsent(
        productId,
            () => CartItem(
          id: productId,
          name: name,
          type: type,
          description: description,
          extraId: extraId,
          instructorName: instructorName,
          startDate: startDate,
          endDate: endDate,
          amount: price,
          duration: duration,
          quantity: 1, // Initial quantity
        ),
      );
    }
    notifyListeners();
  }

  // Method to remove an item completely
  void removeFromCart(String itemId) {
    _items.remove(itemId);
    notifyListeners();
  }

  // Method to update the quantity of an item
  void updateQuantity(String itemId, int newQuantity) {
    if (_items.containsKey(itemId)) {
      final item = _items[itemId]!;
      
      // Không cho phép thay đổi số lượng nếu là lớp học
      if (item.type == 'class') {
        return; // Không làm gì cả nếu là lớp học
      }
      
      if (newQuantity <= 0) {
        // If new quantity is 0 or less, remove the item
        removeFromCart(itemId);
      } else {
        // Update the item's quantity using copyWith
        _items.update(
          itemId,
          (existingItem) => existingItem.copyWith(quantity: newQuantity),
        );
        notifyListeners();
      }
    }
  }

  // Method to clear the entire cart
  void clearCart() {
    _items = {};
    notifyListeners();
  }

  // Toggle selection của một item
  void toggleSelection(String itemId) {
    if (_items.containsKey(itemId)) {
      _items.update(
        itemId,
        (existingItem) => existingItem.copyWith(isSelected: !existingItem.isSelected),
      );
      notifyListeners();
    }
  }

  // Chọn tất cả items
  void selectAll() {
    _items.updateAll((key, item) => item.copyWith(isSelected: true));
    notifyListeners();
  }

  // Bỏ chọn tất cả items
  void deselectAll() {
    _items.updateAll((key, item) => item.copyWith(isSelected: false));
    notifyListeners();
  }

  // Đánh dấu item là pending (đã đăng ký nhưng chưa thanh toán)
  void markAsPending(String itemId) {
    if (_items.containsKey(itemId)) {
      _items.update(
        itemId,
        (existingItem) => existingItem.copyWith(isPending: true),
      );
      notifyListeners();
    }
  }

  // Xóa các items đã được chọn (sau khi thanh toán thành công)
  void removeSelectedItems() {
    _items.removeWhere((key, item) => item.isSelected);
    notifyListeners();
  }
}
