
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../models/user.dart';
import '../models/pricing_plan.dart';
import '../constants/pricing_plans.dart';
import 'membership_detail_screen.dart';

class MembershipScreen extends StatefulWidget {
	const MembershipScreen({super.key});
	@override
	State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
	User? user;
	String selectedCategory = 'all'; // all, basic, standard, vip

	@override
	void initState() {
		super.initState();
		Future.microtask(() {
			final auth = Provider.of<AuthProvider>(context, listen: false);
			user = auth.user;
		});
	}

	List<PricingPlan> getFilteredPlans() {
		if (selectedCategory == 'all') {
			return PricingPlans.allPlans;
		}
		return PricingPlans.getByCategory(selectedCategory);
	}

	bool hasActiveMembership() {
		final userMembership = user?.membership;
		if (userMembership != null && userMembership.endDate != null) {
			return userMembership.endDate!.isAfter(DateTime.now());
		}
		return false;
	}

	void navigateToDetail(PricingPlan plan) {
		Navigator.push(
			context,
			MaterialPageRoute(
				builder: (context) => MembershipDetailScreen(plan: plan),
			),
		);
	}

	@override
	Widget build(BuildContext context) {
		final plans = getFilteredPlans();
		
		return Scaffold(
			appBar: AppBar(
				title: const Text('Danh sách gói thành viên'),
				centerTitle: true,
			),
			body: Column(
				children: [
					// Filter tabs
					Container(
						padding: const EdgeInsets.symmetric(vertical: 12),
						color: Colors.grey[100],
						child: SingleChildScrollView(
							scrollDirection: Axis.horizontal,
							padding: const EdgeInsets.symmetric(horizontal: 16),
							child: Row(
								children: [
									_buildCategoryChip('Tất cả', 'all'),
									const SizedBox(width: 8),
									_buildCategoryChip('Cơ Bản', 'basic'),
									const SizedBox(width: 8),
									_buildCategoryChip('Tiêu Chuẩn', 'standard'),
									const SizedBox(width: 8),
									_buildCategoryChip('VIP', 'vip'),
								],
							),
						),
					),
					
					// Plans grid
					Expanded(
						child: plans.isEmpty
							? const Center(child: Text('Không có gói thành viên nào.'))
							: GridView.builder(
									padding: const EdgeInsets.all(16),
									gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
										crossAxisCount: 2,
										childAspectRatio: 0.75,
										crossAxisSpacing: 16,
										mainAxisSpacing: 16,
									),
									itemCount: plans.length,
									itemBuilder: (context, index) {
										final plan = plans[index];
										return _buildPlanCard(plan);
									},
								),
					),
				],
			),
		);
	}

	Widget _buildCategoryChip(String label, String category) {
		final isSelected = selectedCategory == category;
		return FilterChip(
			label: Text(label),
			selected: isSelected,
			onSelected: (selected) {
				setState(() {
					selectedCategory = category;
				});
			},
			backgroundColor: Colors.white,
			selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
			checkmarkColor: Theme.of(context).primaryColor,
		);
	}

	Widget _buildPlanCard(PricingPlan plan) {
		// Màu theo category
		Color cardColor;
		Color badgeColor;
		switch (plan.color) {
			case 'blue':
				cardColor = Colors.blue[50]!;
				badgeColor = Colors.blue;
				break;
			case 'green':
				cardColor = Colors.green[50]!;
				badgeColor = Colors.green;
				break;
			case 'purple':
				cardColor = Colors.purple[50]!;
				badgeColor = Colors.purple;
				break;
			case 'amber':
				cardColor = Colors.amber[50]!;
				badgeColor = Colors.amber[700]!;
				break;
			default:
				cardColor = Colors.grey[50]!;
				badgeColor = Colors.grey;
		}

		final cartProvider = Provider.of<CartProvider>(context);
		final isInCart = cartProvider.items.containsKey(plan.id);

		return Card(
			elevation: 3,
			color: cardColor,
			shape: RoundedRectangleBorder(
				borderRadius: BorderRadius.circular(16),
				side: isInCart 
					? const BorderSide(color: Colors.orange, width: 2) 
					: BorderSide.none,
			),
			child: InkWell(
				onTap: () => navigateToDetail(plan),
				borderRadius: BorderRadius.circular(16),
				child: Stack(
					children: [
						Padding(
							padding: const EdgeInsets.all(12),
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
							// Badge
							if (plan.badge.isNotEmpty)
								Container(
									padding: const EdgeInsets.symmetric(
										horizontal: 8,
										vertical: 4,
									),
									decoration: BoxDecoration(
										color: badgeColor,
										borderRadius: BorderRadius.circular(8),
									),
									child: Text(
										plan.badge,
										style: const TextStyle(
											color: Colors.white,
											fontSize: 10,
											fontWeight: FontWeight.bold,
										),
										maxLines: 1,
										overflow: TextOverflow.ellipsis,
									),
								)
							else
								const SizedBox(height: 20),
							
							const SizedBox(height: 8),
							
							// Type
							Text(
								plan.type,
								style: TextStyle(
									fontSize: 18,
									fontWeight: FontWeight.bold,
									color: badgeColor,
								),
								maxLines: 1,
								overflow: TextOverflow.ellipsis,
							),
							
							const SizedBox(height: 4),
							
							// Name
							Text(
								plan.name,
								style: TextStyle(
									fontSize: 12,
									color: Colors.grey[700],
								),
								maxLines: 2,
								overflow: TextOverflow.ellipsis,
							),
							
							const Spacer(),
							
							// Price
							Row(
								crossAxisAlignment: CrossAxisAlignment.end,
								children: [
									Expanded(
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.start,
											children: [
												Text(
													'${(plan.price / 1000).toStringAsFixed(0)}K',
													style: TextStyle(
														fontSize: 24,
														fontWeight: FontWeight.bold,
														color: badgeColor,
													),
												),
												Text(
													'${plan.duration} ngày',
													style: TextStyle(
														fontSize: 11,
														color: Colors.grey[600],
													),
												),
											],
										),
									),
									Icon(
										Icons.arrow_forward_ios,
										size: 16,
										color: badgeColor,
									),
								],
							),
							
							const SizedBox(height: 8),
							
							// Popular indicator
							if (plan.popular)
								Row(
									children: [
										Icon(
											Icons.star,
											size: 14,
											color: Colors.amber[700],
										),
										const SizedBox(width: 4),
										Text(
											'Phổ biến',
											style: TextStyle(
												fontSize: 10,
												color: Colors.amber[700],
												fontWeight: FontWeight.bold,
											),
										),
									],
								),
							],
						),
					),
					// Badge Chờ thanh toán
					if (isInCart)
						Positioned(
							top: 8,
							right: 8,
							child: Container(
								padding: const EdgeInsets.symmetric(
									horizontal: 8,
									vertical: 4,
								),
								decoration: BoxDecoration(
									color: Colors.orange,
									borderRadius: BorderRadius.circular(8),
									boxShadow: [
										BoxShadow(
											color: Colors.black.withOpacity(0.2),
											blurRadius: 4,
											offset: const Offset(0, 2),
										),
									],
								),
								child: Row(
									mainAxisSize: MainAxisSize.min,
									children: const [
										Icon(
											Icons.access_time,
											size: 10,
											color: Colors.white,
										),
										SizedBox(width: 3),
										Text(
											'Chờ thanh toán',
											style: TextStyle(
												color: Colors.white,
												fontSize: 9,
												fontWeight: FontWeight.bold,
											),
										),
									],
								),
							),
						),
					],
				),
			),
		);
	}
}
