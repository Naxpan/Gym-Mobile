import 'package:flutter/material.dart';
import '../models/membership.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class MembershipCard extends StatelessWidget {
  final Membership membership;
  final bool isSelected;
  final VoidCallback onSelect;

  const MembershipCard({
    super.key,
    required this.membership,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(membership.type, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Trạng thái: ${membership.status}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text('Giá: ${membership.price} VNĐ', style: const TextStyle(fontSize: 16, color: Colors.green)),
            if (membership.startDate != null && membership.endDate != null)
              Text('Thời hạn: ${membership.endDate!.difference(membership.startDate!).inDays} ngày', style: const TextStyle(fontSize: 16)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? Colors.green : Colors.blue,
              ),
              onPressed: onSelect,
              child: Text(isSelected ? 'Đã chọn' : 'Chọn'),
            ),
            const SizedBox(height: 6),
            Builder(
              builder: (context) => ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(80, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: const Icon(Icons.add_shopping_cart, size: 18),
                label: const Text('Đăng ký', style: TextStyle(fontSize: 13)),
                onPressed: () {
                  final cart = Provider.of<CartProvider>(context, listen: false);
                  cart.addItemToCart(
                    membership.id,
                    membership.type,
                    'membership',
                    membership.price,
                    description: 'Gói thành viên',
                    extraId: membership.id,
                    instructorName: null,
                    startDate: membership.startDate?.toIso8601String(),
                    endDate: membership.endDate?.toIso8601String(),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã thêm gói thành viên để đăng ký!')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
