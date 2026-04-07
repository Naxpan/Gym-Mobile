import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import 'payment_qr_screen.dart';


class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  String _formatDateRange(String startDate, String? endDate) {
    try {
      final DateTime start = DateTime.parse(startDate);
      String formattedStart = '${start.day}/${start.month}/${start.year} ${start.hour}:${start.minute.toString().padLeft(2, '0')}';
      
      if (endDate != null && endDate.isNotEmpty) {
        final DateTime end = DateTime.parse(endDate);
        String formattedEnd = '${end.day}/${end.month}/${end.year} ${end.hour}:${end.minute.toString().padLeft(2, '0')}';
        return '$formattedStart - $formattedEnd';
      }
      
      return formattedStart;
    } catch (e) {
      // Nếu có lỗi khi parse date, trả về chuỗi gốc
      return startDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use .watch to listen for changes in the CartProvider
    final cart = Provider.of<CartProvider>(context);

    // Define vintage colors for consistent styling
    final Color mainVintage = const Color(0xFF8D6748);
    final Color accentVintage = const Color(0xFFC2B280);
    final Color lightVintage = const Color(0xFFF5E9DA);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
        backgroundColor: mainVintage,
        foregroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          // Show delete all button only if the cart is not empty
          if (cart.items.values.isNotEmpty) // Check against .values.isNotEmpty for map
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Xóa tất cả',
              onPressed: () {
                // Show confirmation dialog before clearing the entire cart
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Xác nhận xóa'),
                    content: const Text('Bạn có chắc chắn muốn xóa tất cả các mặt hàng trong giỏ hàng?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(), // Close dialog, do nothing
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () {
                          cart.clearCart(); // Call clearCart from the provider
                          Navigator.of(ctx).pop(); // Close dialog after clearing
                        },
                        // Style the delete button with red color
                        child: const Text('Xóa tất cả', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      backgroundColor: lightVintage, // Main background color of the screen
      // Display "empty cart" UI if there are no items
      body: SafeArea(
        child: cart.items.values.isEmpty
            ? Center(
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: mainVintage.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: mainVintage.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Giỏ hàng của bạn đang trống',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: mainVintage.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hãy thêm các lớp học bạn muốn đăng ký',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mainVintage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios, size: 18),
                    label: const Text(
                      'Tiếp tục tìm lớp học',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            )
      // Display list of products if cart has items
            : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.values.length,
                    itemBuilder: (context, i) {
                      // Get product info at index `i`
                      // Note: Since cart.items is a Map, we need to access values correctly
                      final item = cart.items.values.elementAt(i);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: item.isPending 
                              ? Border.all(color: Colors.orange, width: 2)
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: mainVintage.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Checkbox để chọn item
                              Checkbox(
                                value: item.isSelected,
                                onChanged: (bool? value) {
                                  cart.toggleSelection(item.id);
                                },
                                activeColor: mainVintage,
                              ),
                              const SizedBox(width: 8),
                              // Icon section
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: accentVintage.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Icon(
                                    item.type == 'class'
                                        ? Icons.fitness_center
                                        : Icons.card_membership,
                                    color: mainVintage,
                                    size: 28,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Details section
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Tên lớp học/gói tập với badge pending
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey[800],
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (item.isPending) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.orange,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: const [
                                                Icon(
                                                  Icons.access_time,
                                                  size: 14,
                                                  color: Colors.white,
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Chờ thanh toán',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    
                                    // Loại (Lớp học/Gói tập)
                                    Row(
                                      children: [
                                        Icon(
                                          item.type == 'class' 
                                              ? Icons.fitness_center 
                                              : Icons.card_membership,
                                          size: 16,
                                          color: accentVintage,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          item.type == 'class' ? 'Lớp học' : 'Gói thành viên',
                                          style: TextStyle(
                                            color: accentVintage,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    
                                    // Huấn luyện viên (nếu là lớp học)
                                    if (item.instructorName != null && item.instructorName!.isNotEmpty) ...[
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.person_outline,
                                            size: 16,
                                            color: Colors.grey[600],
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'HLV: ${item.instructorName!}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[700],
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                    
                                    // Thời gian (nếu có)
                                    if (item.startDate != null && item.startDate!.isNotEmpty) ...[
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.event_outlined,
                                            size: 16,
                                            color: Colors.grey[600],
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              _formatDateRange(item.startDate!, item.endDate),
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[700],
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                    ],

                                    // Mô tả (nếu có)
                                    if (item.description?.isNotEmpty ?? false) ...[
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            size: 16,
                                            color: Colors.grey[600],
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              item.description!,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[600],
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                    
                                    // Giá
                                    Text(
                                      '${item.amount.toStringAsFixed(0)} VNĐ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: mainVintage,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10), // Space between details and action buttons
                      // --- Quantity Adjustment and Delete Button Section ---
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // --- Delete Item Button ---
                                  GestureDetector(
                                    onTap: () => cart.removeFromCart(item.id), // Call remove from cart function
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.10), // Faint red background
                                        borderRadius: BorderRadius.circular(10), // Rounded corners
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min, // Fit content
                                        children: const [
                                          Icon(Icons.delete, color: Colors.red, size: 20), // Delete icon
                                          SizedBox(width: 2),
                                          Text('Xóa', style: TextStyle(color: Colors.red, fontSize: 14)), // "Delete" text
                                        ],
                                      ),
                                    ),
                                  ),

                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (cart.items.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Nút chọn tất cả / bỏ chọn tất cả
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Đã chọn: ${cart.selectedItemCount}/${cart.itemCount}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  if (cart.selectedItemCount == cart.itemCount) {
                                    cart.deselectAll();
                                  } else {
                                    cart.selectAll();
                                  }
                                },
                                child: Text(
                                  cart.selectedItemCount == cart.itemCount
                                      ? 'Bỏ chọn tất cả'
                                      : 'Chọn tất cả',
                                  style: TextStyle(
                                    color: mainVintage,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tổng thanh toán:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[800],
                                ),
                              ),
                              Text(
                                '${cart.selectedTotalAmount.toStringAsFixed(0)} VNĐ',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: mainVintage,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cart.hasSelectedItems ? mainVintage : Colors.grey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              onPressed: !cart.hasSelectedItems ? null : () {
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Center(
                                              child: Container(
                                                width: 40,
                                                height: 4,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[300],
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Text(
                                              'Xác nhận thanh toán',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: mainVintage,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Bạn đang thanh toán ${cart.selectedItemCount} lớp học',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            ...cart.selectedItems.map((item) => Padding(
                                              padding: const EdgeInsets.only(bottom: 12),
                                              child: Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[50],
                                                  borderRadius: BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: Colors.grey[200]!,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.all(8),
                                                      decoration: BoxDecoration(
                                                        color: accentVintage.withOpacity(0.1),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Icon(
                                                        item.type == 'class'
                                                            ? Icons.fitness_center
                                                            : Icons.card_membership,
                                                        color: mainVintage,
                                                        size: 24,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            item.name,
                                                            style: const TextStyle(
                                                              fontWeight: FontWeight.w500,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          if (item.instructorName != null)
                                                            Text(
                                                              'HLV: ${item.instructorName}',
                                                              style: TextStyle(
                                                                color: Colors.grey[600],
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    Text(
                                                      '${item.amount} VNĐ',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.w500,
                                                        color: mainVintage,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )).toList(),
                                            const SizedBox(height: 20),
                                            Container(
                                              padding: const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: Colors.grey[50],
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: Colors.grey[200]!),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Tổng thanh toán:',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w500,
                                                      color: Colors.grey[800],
                                                    ),
                                                  ),
                                                  Text(
                                                    '${cart.selectedTotalAmount.toStringAsFixed(0)} VNĐ',
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                      color: mainVintage,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: mainVintage,
                                                  padding: const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                ),
                                                onPressed: () async {
                                                  Navigator.pop(context); // Close confirmation sheet
                                                  final result = await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => PaymentQRScreen(
                                                        amount: cart.selectedTotalAmount,
                                                      ),
                                                    ),
                                                  );

                                                  if (result == true) { // Payment confirmed
                                                    cart.removeSelectedItems(); // Xóa các items đã thanh toán
                                                    if (context.mounted) {
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        const SnackBar(
                                                          content: Text('Thanh toán thành công!'),
                                                          backgroundColor: Colors.green,
                                                        ),
                                                      );
                                                    }
                                                  }
                                                },
                                                child: const Text(
                                                  'Xác nhận thanh toán',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            SizedBox(
                                              width: double.infinity,
                                              child: TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.grey[600],
                                                ),
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text('Hủy'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.payment),
                                  const SizedBox(width: 8),
                                  Text(
                                    cart.selectedItemCount == cart.itemCount
                                        ? 'Thanh toán tất cả'
                                        : 'Thanh toán (${cart.selectedItemCount})',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      // No bottomNavigationBar needed as we have a fixed bottom container in the body
    ));
  }
}
