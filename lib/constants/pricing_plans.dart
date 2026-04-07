import '../models/pricing_plan.dart';

class PricingPlans {
  // BASIC PLANS
  static final basicMonthly = PricingPlan(
    id: "basic-monthly",
    name: "Gói Cơ Bản Hàng Tháng",
    price: 399000,
    duration: 30,
    type: "Basic",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Chỉ sử dụng khu vực tập luyện chính",
      "Giờ tập: 08:00 - 22:00 hàng ngày",
      "Tủ đồ tiêu chuẩn trong thời gian tập",
      "Nước uống miễn phí",
      "Hỗ trợ hướng dẫn ban đầu",
    ],
    color: "blue",
    badge: "Tiết kiệm",
    category: "basic",
  );

  static final basicQuarterly = PricingPlan(
    id: "basic-quarterly",
    name: "Gói Cơ Bản 3 Tháng",
    price: 1089000,
    duration: 90,
    type: "Basic",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Chỉ sử dụng khu vực tập luyện chính",
      "Giờ tập: 08:00 - 22:00 hàng ngày",
      "Tủ đồ tiêu chuẩn trong thời gian tập",
      "Nước uống miễn phí",
      "01 buổi tư vấn dinh dưỡng cơ bản",
      "Khăn tập tiêu chuẩn",
    ],
    color: "blue",
    badge: "Phổ biến",
    category: "basic",
    popular: true,
  );

  static final basicAnnual = PricingPlan(
    id: "basic-annual",
    name: "Gói Cơ Bản 12 Tháng",
    price: 3999000,
    duration: 365,
    type: "Basic",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Chỉ sử dụng khu vực tập luyện chính",
      "Giờ tập: 08:00 - 22:00 hàng ngày",
      "Tủ đồ tiêu chuẩn trong thời gian tập",
      "Nước uống miễn phí",
      "02 buổi tư vấn dinh dưỡng cơ bản",
      "Khăn tập tiêu chuẩn",
      "Đánh giá thể chất 2 lần/năm",
    ],
    color: "blue",
    badge: "Tiết kiệm 20%",
    category: "basic",
  );

  static final basicOffpeak = PricingPlan(
    id: "basic-offpeak",
    name: "Gói Cơ Bản Giờ Thấp Điểm",
    price: 299000,
    duration: 30,
    type: "Basic",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Chỉ được tập từ 10:00 - 16:00 các ngày trong tuần",
      "Không được sử dụng vào ngày cuối tuần và ngày lễ",
      "Chỉ sử dụng khu vực tập luyện chính",
      "Tủ đồ tiêu chuẩn trong thời gian tập",
      "Nước uống miễn phí",
    ],
    color: "blue",
    badge: "Siêu tiết kiệm",
    category: "basic",
  );

  // STANDARD PLANS
  static final standardMonthly = PricingPlan(
    id: "standard-monthly",
    name: "Gói Tiêu Chuẩn Hàng Tháng",
    price: 699000,
    duration: 30,
    type: "Standard",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Tham gia Yoga và Group X tại CLB đã chọn",
      "Giờ tập: 06:00 - 23:00 hàng ngày",
      "Sử dụng dịch vụ thư giãn (sauna, steambath)",
      "Tủ đồ cao cấp trong thời gian tập",
      "Nước uống và khăn tập miễn phí",
      "01 buổi định hướng luyện tập và tư vấn dinh dưỡng",
    ],
    color: "green",
    badge: "Phổ biến",
    category: "standard",
    popular: true,
  );

  static final standardQuarterly = PricingPlan(
    id: "standard-quarterly",
    name: "Gói Tiêu Chuẩn 3 Tháng",
    price: 1899000,
    duration: 90,
    type: "Standard",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Tham gia Yoga và Group X tại CLB đã chọn",
      "Giờ tập: 06:00 - 23:00 hàng ngày",
      "Sử dụng dịch vụ thư giãn (sauna, steambath)",
      "Tủ đồ cao cấp trong thời gian tập",
      "Nước uống và khăn tập miễn phí",
      "02 buổi định hướng luyện tập với PT",
      "Đánh giá thể chất 1 lần/quý",
      "Giảm 10% dịch vụ Spa",
    ],
    color: "green",
    badge: "Tiết kiệm 10%",
    category: "standard",
  );

  static final standardAnnual = PricingPlan(
    id: "standard-annual",
    name: "Gói Tiêu Chuẩn 12 Tháng",
    price: 6999000,
    duration: 365,
    type: "Standard",
    features: [
      "Tập luyện tại 02 CLB bất kỳ",
      "Tham gia Yoga và Group X tại cả 2 CLB đã chọn",
      "Giờ tập: 06:00 - 23:00 hàng ngày",
      "Sử dụng dịch vụ thư giãn (sauna, steambath)",
      "Tủ đồ cố định tại CLB chính",
      "Nước uống và khăn tập miễn phí",
      "04 buổi định hướng luyện tập với PT",
      "Đánh giá thể chất 2 lần/năm",
      "Giảm 15% dịch vụ Spa",
      "01 người thân được giảm 10% khi đăng ký cùng",
    ],
    color: "green",
    badge: "Tiết kiệm 15%",
    category: "standard",
  );

  static final standardWeekend = PricingPlan(
    id: "standard-weekend",
    name: "Gói Tiêu Chuẩn Cuối Tuần",
    price: 399000,
    duration: 30,
    type: "Standard",
    features: [
      "Tập luyện tại 01 CLB đã chọn",
      "Chỉ được sử dụng vào Thứ 7 và Chủ Nhật",
      "Giờ tập: 06:00 - 23:00 ngày cuối tuần",
      "Tham gia Yoga và Group X vào cuối tuần",
      "Sử dụng dịch vụ thư giãn (sauna, steambath)",
      "Tủ đồ cao cấp trong thời gian tập",
      "Nước uống và khăn tập miễn phí",
    ],
    color: "green",
    badge: "Dành cho dân văn phòng",
    category: "standard",
  );

  // VIP PLANS
  static final vipMonthly = PricingPlan(
    id: "vip-monthly",
    name: "Gói VIP Hàng Tháng",
    price: 1499000,
    duration: 30,
    type: "VIP",
    features: [
      "Tập luyện tại tất cả CLB trong hệ thống",
      "Tham gia Yoga và Group X tại tất cả CLB",
      "Giờ tập: không giới hạn 24/7",
      "Sử dụng không giới hạn dịch vụ thư giãn",
      "Tủ đồ VIP cố định tại CLB chính",
      "Nước uống và khăn tập cao cấp miễn phí",
      "02 buổi tập với huấn luyện viên cá nhân mỗi tháng",
      "Ưu tiên đặt lịch các lớp tập đặc biệt",
      "Giảm 15% dịch vụ Spa và massage",
    ],
    color: "purple",
    badge: "Trải nghiệm VIP",
    category: "vip",
    popular: true,
  );

  static final vipQuarterly = PricingPlan(
    id: "vip-quarterly",
    name: "Gói VIP 3 Tháng",
    price: 3999000,
    duration: 90,
    type: "VIP",
    features: [
      "Tập luyện tại tất cả CLB trong hệ thống",
      "Tham gia Yoga và Group X tại tất cả CLB",
      "Giờ tập: không giới hạn 24/7",
      "Sử dụng không giới hạn dịch vụ thư giãn",
      "Tủ đồ VIP cố định tại CLB chính",
      "Nước uống và khăn tập cao cấp miễn phí",
      "06 buổi tập với huấn luyện viên cá nhân (2 buổi/tháng)",
      "Ưu tiên đặt lịch các lớp tập đặc biệt",
      "Giảm 20% dịch vụ Spa và massage",
      "Đánh giá thể chất và dinh dưỡng chuyên sâu 1 lần/quý",
      "Gửi xe VIP",
    ],
    color: "purple",
    badge: "Tiết kiệm 10%",
    category: "vip",
  );

  static final vipAnnual = PricingPlan(
    id: "vip-annual",
    name: "Gói VIP 12 Tháng",
    price: 14999000,
    duration: 365,
    type: "VIP",
    features: [
      "Tập luyện tại tất cả CLB trong hệ thống",
      "Tham gia Yoga và Group X tại tất cả CLB",
      "Giờ tập: không giới hạn 24/7",
      "Sử dụng không giới hạn dịch vụ thư giãn",
      "Tủ đồ VIP cố định tại CLB chính",
      "Phòng thay đồ riêng tại CLB chính",
      "Nước uống và khăn tập cao cấp miễn phí",
      "24 buổi tập với huấn luyện viên cá nhân (2 buổi/tháng)",
      "Ưu tiên đặt lịch các lớp tập đặc biệt",
      "Giảm 25% dịch vụ Spa và massage",
      "Đánh giá thể chất và dinh dưỡng chuyên sâu 1 lần/quý",
      "Gửi xe VIP và dịch vụ đưa đón trong bán kính 5km",
      "Được mang 1 người thân tập cùng 2 lần/tháng",
    ],
    color: "purple",
    badge: "Tiết kiệm 15%",
    category: "vip",
  );

  static final vipPlatinum = PricingPlan(
    id: "vip-platinum",
    name: "Gói Platinum 12 Tháng",
    price: 24999000,
    duration: 365,
    type: "Platinum",
    features: [
      "Tất cả quyền lợi của gói VIP 12 Tháng",
      "Phòng tập riêng theo yêu cầu (2 giờ/tuần)",
      "Huấn luyện viên cá nhân độc quyền (3 buổi/tuần)",
      "Tư vấn dinh dưỡng và chế độ ăn uống cá nhân hóa",
      "Đánh giá thể chất và sinh học phân tử 2 lần/năm",
      "Gửi xe VIP và dịch vụ đưa đón không giới hạn bán kính",
      "Được mang 2 người thân tập cùng 4 lần/tháng",
      "Tặng 10 buổi tập cho người thân/bạn bè",
      "Ưu tiên tham gia các sự kiện độc quyền của CLB",
      "Tư vấn sức khỏe toàn diện với bác sĩ thể thao 1 lần/quý",
    ],
    color: "amber",
    badge: "Cao cấp nhất",
    category: "vip",
  );

  // Danh sách tất cả các gói
  static List<PricingPlan> get allPlans => [
        // Basic
        basicMonthly,
        basicQuarterly,
        basicAnnual,
        basicOffpeak,
        // Standard
        standardMonthly,
        standardQuarterly,
        standardAnnual,
        standardWeekend,
        // VIP
        vipMonthly,
        vipQuarterly,
        vipAnnual,
        vipPlatinum,
      ];

  // Lọc theo category
  static List<PricingPlan> getByCategory(String category) {
    return allPlans.where((plan) => plan.category == category).toList();
  }

  // Lấy các gói phổ biến
  static List<PricingPlan> get popularPlans {
    return allPlans.where((plan) => plan.popular).toList();
  }

  // Tìm gói theo ID
  static PricingPlan? findById(String id) {
    try {
      return allPlans.firstWhere((plan) => plan.id == id);
    } catch (e) {
      return null;
    }
  }

  // Lấy danh sách categories
  static List<String> get categories => ['basic', 'standard', 'vip'];

  // Lấy danh sách types
  static List<String> get types => ['Basic', 'Standard', 'VIP', 'Platinum'];
}
