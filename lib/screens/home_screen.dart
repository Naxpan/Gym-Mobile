import 'account_screen.dart'; // Assuming AccountScreen is in the same directory
import 'package:flutter/material.dart';
import 'membership_screen.dart'; // Assuming MembershipScreen is in the same directory
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart'; // Import AuthProvider
import '../providers/cart_provider.dart'; // Import CartProvider
import '../screens/login_screen.dart';     // Import LoginScreen
import '../models/user.dart';             // Import User model to use
import '../providers/club_provider.dart';
import 'all_clubs_screen.dart'; // Assuming AllClubsScreen is in the same directory
import '../services/feedback_service.dart';
import '../models/feedback.dart';
import 'cart_screen.dart' as cart; // Import CartScreen with alias
import 'class_tab_screen.dart'; // Import ClassTabScreen for class tab
import 'services_screen.dart'; // Import ServicesScreen
import 'schedule_screen.dart'; // Import ScheduleScreen
import 'notification_screen.dart'; // Import NotificationScreen
import 'profile_screen.dart'; // Import ProfileScreen
import '../widgets/notification_badge.dart'; // Import NotificationBadge

// import 'package:carousel_slider/carousel_slider.dart' as slider; // Đã xóa vì không dùng nữa

// --- Cần thêm dependency vào pubspec.yaml ---
// dependencies:
//   flutter:
//     sdk: flutter
//   provider: ^6.0.5
//   http: ^1.1.0
//   shared_preferences: ^2.2.2
//   # carousel_slider: ^4.2.1 # <-- Đã xóa dòng này
//   flutter_lints: ^3.0.1
// --- ---

class HomeScreen extends StatefulWidget {
  static const routeName = '/home'; // Định nghĩa routeName
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FeedbackService _feedbackService = FeedbackService();
  
  // Sample data for gym news
  final List<Map<String, String>> _gymNews = [
    {
      'imageUrl': 'https://images.unsplash.com/photo-1503676382389-4809596d5290?auto=format&fit=crop&w=400&q=80',
      'title': 'Khai trương phòng tập mới',
      'summary': 'Phòng gym ABC vừa khai trương với nhiều trang thiết bị hiện đại.'
    },
    {
      'imageUrl': 'https://images.unsplash.com/photo-1519864600265-abb23847ef2c?auto=format&fit=crop&w=400&q=80',
      'title': 'Giải đấu thể hình 2025',
      'summary': 'Giải đấu thể hình toàn quốc sẽ diễn ra vào tháng 11 tới.'
    },
    {
      'imageUrl': 'https://images.unsplash.com/photo-1465101046530-73398c7f28ca?auto=format&fit=crop&w=400&q=80',
      'title': 'Ưu đãi hội viên tháng này',
      'summary': 'Nhiều ưu đãi hấp dẫn dành cho hội viên đăng ký mới trong tháng.'
    },
  ];
  // Sample data for workout guides
  final List<Map<String, String>> _workoutGuides = [
    {
      'imageUrl': 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&w=400&q=80',
      'title': 'Hướng dẫn tập Gym cơ bản',
      'description': 'Các bài tập và kỹ thuật dành cho người mới bắt đầu.'
    },
    {
      'imageUrl': 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=400&q=80',
      'title': 'Yoga cho sức khỏe',
      'description': 'Các động tác yoga giúp tăng cường sức khỏe và sự dẻo dai.'
    },
    {
      'imageUrl': 'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=400&q=80',
      'title': 'Cardio đốt mỡ',
      'description': 'Hướng dẫn các bài tập cardio giúp giảm mỡ hiệu quả.'
    },
    {
      'imageUrl': 'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=400&q=80',
      'title': 'Tập luyện nhóm',
      'description': 'Các bài tập nhóm giúp tăng động lực và hiệu quả.'
    },
  ];
  late final PageController _sloganController;
  int _sloganIndex = 0;
  @override
  void initState() {
    super.initState();
    _sloganController = PageController(initialPage: 0);
    // Auto-scroll slogan
    Future.microtask(() {
      if (mounted) {
        _startSloganAutoScroll();
      }
    });
    // DO NOT initialize _widgetOptions here. Initialize in didChangeDependencies.
  }

  void _startSloganAutoScroll() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;
      setState(() {
        _sloganIndex = (_sloganIndex + 1) % _quotes.length;
      });
      if (_sloganController.hasClients) {
        _sloganController.animateToPage(
          _sloganIndex,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
      return true;
    });
  }

  void _showContactDialog(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.support_agent, color: mainVintage, size: 28),
              const SizedBox(width: 12),
              const Text(
                'Liên hệ hỗ trợ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bạn cần hỗ trợ? Hãy liên hệ với chúng tôi:',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),
                _buildContactItem(
                  icon: Icons.phone,
                  title: 'Hotline',
                  value: '1900 xxxx',
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                _buildContactItem(
                  icon: Icons.email,
                  title: 'Email',
                  value: 'support@gym.com',
                  color: Colors.blue,
                ),
                const SizedBox(height: 16),
                _buildContactItem(
                  icon: Icons.location_on,
                  title: 'Địa chỉ',
                  value: '123 Đường ABC, Quận XYZ, TP.HCM',
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                _buildContactItem(
                  icon: Icons.access_time,
                  title: 'Giờ làm việc',
                  value: '6:00 - 22:00 (Thứ 2 - Chủ nhật)',
                  color: Colors.orange,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Đóng',
                style: TextStyle(
                  color: mainVintage,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSidebar(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role ?? 'User';
    
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (BuildContext buildContext, Animation animation, Animation secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.75,
              height: MediaQuery.of(context).size.height,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  bottomLeft: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User profile section
                    Material(
                      color: Colors.white,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ProfileScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundColor: Colors.grey[300],
                                child: Icon(Icons.person, size: 36, color: Colors.grey[700]),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      authProvider.user?.fullName ?? authProvider.user?.username ?? 'User',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      userRole.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: Colors.grey[300]),
                    // Menu items
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          _buildAnimatedSidebarItem(
                            title: 'Thành viên',
                            delay: 0,
                            onTap: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const MembershipScreen()),
                              );
                            },
                          ),
                          Divider(height: 1, color: Colors.grey[300]),
                          _buildAnimatedSidebarItem(
                            title: 'Dịch vụ',
                            delay: 50,
                            onTap: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const ServicesScreen()),
                              );
                            },
                          ),
                          Divider(height: 1, color: Colors.grey[300]),
                          _buildAnimatedSidebarItem(
                            title: 'Câu lạc bộ',
                            delay: 100,
                            onTap: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const AllClubsScreen()),
                              );
                            },
                          ),
                          Divider(height: 1, color: Colors.grey[300]),
                          _buildAnimatedSidebarItem(
                            title: 'Lớp học',
                            delay: 150,
                            onTap: () {
                              Navigator.of(context).pop();
                              setState(() {
                                _selectedIndex = 2;
                              });
                            },
                          ),
                          Divider(height: 1, color: Colors.grey[300]),
                          _buildAnimatedSidebarItem(
                            title: 'Lịch học',
                            delay: 200,
                            onTap: () {
                              Navigator.of(context).pop();
                              setState(() {
                                _selectedIndex = 1;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    // Settings and Help at bottom
                    Divider(height: 1, color: Colors.grey[300]),
                    _buildAnimatedSidebarItem(
                      title: 'Settings',
                      delay: 250,
                      onTap: () {
                        Navigator.of(context).pop();
                        // TODO: Navigate to settings
                      },
                    ),
                    Divider(height: 1, color: Colors.grey[300]),
                    _buildAnimatedSidebarItem(
                      title: 'Help & Support',
                      delay: 300,
                      onTap: () {
                        Navigator.of(context).pop();
                        _showContactDialog(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );
      },
    );
  }

  Widget _buildAnimatedSidebarItem({
    required String title,
    required int delay,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset((1 - value) * 50, 0),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: InkWell(
        onTap: onTap,
        splashColor: const Color(0xFF8D6748).withOpacity(0.1),
        highlightColor: const Color(0xFF8D6748).withOpacity(0.05),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sloganController.dispose();
    super.dispose();
  }
  // Widget for nice feature buttons
  Widget _buildFeatureButton({required IconData icon, required String label, required VoidCallback onTap}) {
    final Color vintageColor = const Color(0xFF8D6748);
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: vintageColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: vintageColor.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 70,
          child: Text(label, style: TextStyle(color: vintageColor, fontWeight: FontWeight.w600, fontSize: 13), textAlign: TextAlign.center),
        ),
      ],
    );
  }
  int _selectedIndex = 0; // Index for BottomNavigationBar

  // List of child screens to be displayed
  late List<Widget> _widgetOptions;

  // --- Sample data for sections ---
  // TODO: Replace with data fetched from API
  final List<String> _quotes = [
    "Sức khỏe là vàng, hãy chăm sóc nó mỗi ngày.",
    "Đừng đợi đến khi mệt mỏi mới tập luyện.",
    "Mỗi giọt mồ hôi hôm nay là một nụ cười ngày mai.",
    "Kỷ luật là cầu nối giữa mục tiêu và thành tựu.",
    "Hãy là phiên bản tốt nhất của chính bạn.",
  ];

  // List of options/categories (e.g., types of workouts)
  final List<Map<String, dynamic>> _options = [
    {'icon': Icons.fitness_center, 'label': 'GYM', 'color': Colors.redAccent}, // Using vintage accent color
    {'icon': Icons.directions_bike, 'label': 'Cycling', 'color': Colors.orangeAccent},
    {'icon': Icons.fitness_center, 'label': 'Yoga', 'color': Colors.teal},
    {'icon': Icons.trending_up, 'label': 'Circuit Training', 'color': Colors.blueAccent},
    {'icon': Icons.directions_run, 'label': 'Dance', 'color': Colors.pinkAccent},
    {'icon': Icons.group, 'label': 'GroupX', 'color': Colors.purpleAccent},
  ];

  // Sample data for banner ads
  // TODO: Fetch this data from an API and it might have links or actions
  final List<String> _bannerUrls = [
    'https://via.placeholder.com/600/FFEB3B/000000?text=Special+Offer!', // Yellow
    'https://via.placeholder.com/600/FF9800/FFFFFF?text=New+Classes+Added!', // Orange
    'https://via.placeholder.com/600/9C27B0/FFFFFF?text=Join+Our+Challenge!', // Purple
  ];


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Lấy role của user
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();
    
    // Initialize _widgetOptions dựa trên role
    if (userRole == 'trainer') {
      // Trainer: chỉ có 3 tab (Home, Lịch dạy, Lớp phụ trách, Tài khoản)
      _widgetOptions = <Widget>[
        _buildMainScreenContent(context),
        const ScheduleScreen(), // Sẽ đổi title thành "Lịch dạy" trong build
        const ClassTabScreen(), // Sẽ đổi title thành "Lớp phụ trách" trong build
        const AccountScreen(),
      ];
    } else {
      // User: giữ nguyên
      _widgetOptions = <Widget>[
        _buildMainScreenContent(context),
        const ScheduleScreen(), // Schedule screen showing class timetable
        const ClassTabScreen(), // Tab screen showing all classes and registered classes
        const AccountScreen(),  // Make sure AccountScreen is correctly defined and exported in account_screen.dart
      ];
    }
    
    // Fetch clubs when HomeScreen is loaded
    final clubProvider = Provider.of<ClubProvider>(context, listen: false);
    // Fetch only if the list is empty and not already loading
    if (clubProvider.clubs.isEmpty && !clubProvider.loading) {
      clubProvider.fetchClubs();
    }
  }

  // --- Function to build the main content of the Home screen ---
  Widget _buildMainScreenContent(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final clubProvider = Provider.of<ClubProvider>(context);
    final userRole = authProvider.user?.role?.toLowerCase();

    final Color mainVintage = const Color(0xFF8D6748);
    final Color lightVintage = const Color(0xFFF5E9DA);
    final Color accentVintage = const Color(0xFFC2B280);
    final Color oliveVintage = const Color(0xFFB2A98F);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [lightVintage, Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Featured Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 72, bottom: 48, left: 20, right: 20),
              decoration: BoxDecoration(
                color: mainVintage,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: mainVintage.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: accentVintage.withOpacity(0.2),
                        child: Icon(Icons.person, size: 36, color: mainVintage),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Xin chào!', style: TextStyle(fontSize: 18, color: Colors.white70)),
                            Text(
                              authProvider.user?.fullName ?? authProvider.user?.username ?? 'User',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      // Hiển thị nút giỏ hàng cho user với badge
                      if (userRole == 'user')
                        Consumer<CartProvider>(
                          builder: (context, cartProvider, child) {
                            final itemCount = cartProvider.itemCount;
                            return Stack(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 28),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const cart.CartScreen()),
                                    );
                                  },
                                ),
                                if (itemCount > 0)
                                  Positioned(
                                    right: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 1.5),
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 18,
                                        minHeight: 18,
                                      ),
                                      child: Text(
                                        itemCount > 99 ? '99+' : '$itemCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      // Hiển thị nút thông báo với badge (số chưa đọc)
                      const NotificationBadge(
                        iconColor: Colors.white,
                        iconSize: 28,
                        pollingInterval: 30, // Auto-refresh mỗi 30 giây
                      ),
                      if (userRole == 'user')
                        IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                          onPressed: () {
                            _showSidebar(context);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            // Horizontal slogan carousel
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              decoration: BoxDecoration(
                color: accentVintage.withOpacity(0.13),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accentVintage.withOpacity(0.3)),
              ),
              child: SizedBox(
                height: 56,
                child: PageView.builder(
                  controller: _sloganController,
                  itemCount: _quotes.length,
                  physics: const NeverScrollableScrollPhysics(), // Disable manual scrolling
                  itemBuilder: (context, i) => Center(
                    child: Text(
                      _quotes[i],
                      style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: mainVintage.withOpacity(0.85)),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Clubs vertical list (from API)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Câu lạc bộ phổ biến', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: mainVintage)),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AllClubsScreen()),
                      );
                    },
                    child: Text('View All', style: TextStyle(color: accentVintage, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 200,
              child: clubProvider.loading
                  ? const Center(child: CircularProgressIndicator())
                  : clubProvider.error != null
                  ? Center(child: Text('Lỗi: ${clubProvider.error}', style: TextStyle(color: Colors.red)))
                  : clubProvider.clubs.isEmpty
                  ? const Center(child: Text('Không có câu lạc bộ nào'))
                  : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: clubProvider.clubs.length > 3 ? 3 : clubProvider.clubs.length, // Show max 3 clubs
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final club = clubProvider.clubs[i];
                  return Container(
                    width: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: mainVintage.withOpacity(0.18)),
                      boxShadow: [
                        BoxShadow(
                          color: mainVintage.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                          child: Image.network(
                            club.image ?? '',
                            height: 90,
                            width: 220,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container( // Placeholder for broken images
                              height: 90,
                              width: 220,
                              color: Colors.grey[300],
                              child: Icon(Icons.broken_image, color: Colors.grey[500]),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                club.name ?? '',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: mainVintage),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                club.description ?? '',
                                style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // --- All Clubs Screen (Placeholder for now) ---
            const SizedBox(height: 32),
            // Workout Guides Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Hướng dẫn tập luyện', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: mainVintage)),
            ),
            const SizedBox(height: 16),
            // Horizontal list of workout guides
            SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _workoutGuides.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final guide = _workoutGuides[i];
                  return Container(
                    width: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: mainVintage.withOpacity(0.18)),
                      boxShadow: [
                        BoxShadow(
                          color: mainVintage.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                          child: Image.network(
                            guide['imageUrl'] as String? ?? '',
                            height: 90,
                            width: 220,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 90,
                              width: 220,
                              color: Colors.grey[300],
                              child: Icon(Icons.broken_image, color: Colors.grey[500]),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guide['title'] as String? ?? '',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: mainVintage),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                guide['description'] as String? ?? '',
                                style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            // Gym News Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Tin tức Gym', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF8D6748))),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _gymNews.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final news = _gymNews[i];
                  return Container(
                    width: 220,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Color(0xFF8D6748).withOpacity(0.18)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF8D6748).withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                          child: Image.network(
                            news['imageUrl'] as String? ?? '',
                            height: 80,
                            width: 220,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 80,
                              width: 220,
                              color: Colors.grey[300],
                              child: Icon(Icons.broken_image, color: Colors.grey[500]),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                news['title'] as String? ?? '',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF8D6748)),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                news['summary'] as String? ?? '',
                                style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            // Reviews Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Đánh giá', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF8D6748))),
            ),
            const SizedBox(height: 16),
            // Use FutureBuilder to properly rebuild when data loads
            FutureBuilder<List<FeedbackModel>>(
              future: _feedbackService.fetchFeedbacks(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (snapshot.hasError) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                        const SizedBox(height: 12),
                        Text('Lỗi: ${snapshot.error}',
                          style: TextStyle(color: Colors.red[700], fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }
                
                final feedbacks = snapshot.data ?? [];
                
                if (feedbacks.isEmpty) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Color(0xFF8D6748).withOpacity(0.18)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF8D6748).withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.reviews, size: 48, color: Color(0xFF8D6748)),
                        const SizedBox(height: 12),
                        Text('Chưa có đánh giá nào',
                          style: TextStyle(color: Colors.grey[700], fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }
                
                return SizedBox(
                  height: 200,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: feedbacks.length > 5 ? 5 : feedbacks.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, i) {
                      final feedback = feedbacks[i];
                      // Get username from feedback
                      String displayName = 'Anonymous';
                      if (!feedback.isAnonymous && feedback.user != null) {
                        displayName = feedback.user!.fullName ?? feedback.user!.username ?? 'User';
                      }
                      
                      return Container(
                        width: 280,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Color(0xFF8D6748).withOpacity(0.18)),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF8D6748).withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // User info and rating
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Color(0xFF8D6748).withOpacity(0.1),
                                  child: Icon(Icons.person, color: Color(0xFF8D6748), size: 20),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF8D6748),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: List.generate(5, (index) {
                                          return Icon(
                                            index < feedback.overallRating
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: Colors.amber,
                                            size: 16,
                                          );
                                        }),
                                      )],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Feedback content
                            Expanded(
                              child: Text(
                                feedback.content,
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Date
                            Text(
                              _formatFeedbackDate(feedback.createdAt),
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 48),
    ],
        ),
      ),
    );
  }

  // Separate function for the quote section, as carousel_slider is not used
  Widget _buildQuoteSection() {
    final Color mainVintage = const Color(0xFF8D6748);
    final Color accentVintage = const Color(0xFFC2B280);
    // Since carousel_slider is removed, we can display a static quote or use another widget
    // Here, I'll display the first quote or a placeholder message
    return Center(
      child: Text(
        _quotes.isNotEmpty ? _quotes[0] : "No quotes available.",
        style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: mainVintage.withOpacity(0.85)),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
  
  String _formatFeedbackDate(DateTime? date) {
    if (date == null) return '';
    
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} phút trước';
      }
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }


  // --- Widget for each Option/Category ---
  Widget _buildOptionItem(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell( // Use InkWell for tap effect
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1), // Light background color
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: color.withOpacity(0.5), width: 1), // Colored border
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // Shrink to content
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // --- Widget for each club ---
  Widget _buildClubItem(BuildContext context, String imageUrl, String name, String description, Color mainColor, Color lightColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: BorderSide(color: mainColor.withOpacity(0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // --- Club Image ---
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.network(
                imageUrl ?? '',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container( // Placeholder if image fails
                  width: 70, height: 70,
                  color: Colors.grey[300],
                  child: Icon(Icons.broken_image, color: Colors.grey[500]),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // --- Club Info ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name ?? '', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: mainColor)),
                  const SizedBox(height: 4),
                  Text(
                    description ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                    maxLines: 2, // Limit to 2 lines
                    overflow: TextOverflow.ellipsis, // Add ellipsis if text is too long
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget for Placeholder Screen ---
  Widget _buildPlaceholderScreen(BuildContext context, String title) {
    // Get colors from theme for placeholder
    final Color mainColor = Theme.of(context).primaryColor;
    final Color lightColor = Theme.of(context).colorScheme.surfaceVariant;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: lightColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: mainColor.withOpacity(0.3), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // Make column shrink to content
          children: [
            Icon(Icons.construction_rounded, size: 60, color: mainColor.withOpacity(0.6)),
            const SizedBox(height: 16),
            Text(
              '$title Section Under Construction',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: mainColor, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'More features coming soon!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // --- Handler for BottomNavigationBar taps ---
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();

    // --- Vintage Color Scheme ---
    final Color mainVintage = const Color(0xFF8D6748);
    final Color lightVintage = const Color(0xFFF5E9DA);
    final Color accentVintage = const Color(0xFFC2B280);
    // final Color oliveVintage = const Color(0xFFB2A98F); // oliveVintage is defined but not used

    return Scaffold(
      body: Center(
        // Display the screen corresponding to the selected tab
        child: _widgetOptions.elementAt(_selectedIndex), // Use _selectedIndex directly
      ),
      // --- Bottom Navigation Bar ---
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: 'Trang chủ',
            activeIcon: Icon(Icons.home, color: mainVintage), // Active icon color
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_today),
            label: userRole == 'trainer' ? 'Lịch dạy' : 'Lịch học',
            activeIcon: Icon(Icons.calendar_today, color: mainVintage), // Active icon color
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.fitness_center),
            label: userRole == 'trainer' ? 'Lớp phụ trách' : 'Lớp học',
            activeIcon: Icon(Icons.fitness_center, color: mainVintage), // Active icon color
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_pin),
            label: 'Tài khoản',
            activeIcon: Icon(Icons.person_pin, color: mainVintage), // Active icon color
          ),
        ],
        currentIndex: _selectedIndex, // Use _selectedIndex directly
        selectedItemColor: mainVintage, // Color for the selected item
        unselectedItemColor: Colors.grey[600], // Color for unselected items
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // Use fixed type for consistent behavior
        backgroundColor: lightVintage, // Background color of the navigation bar
      ),
    );
  }
}
