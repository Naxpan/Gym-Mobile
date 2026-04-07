import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../models/user.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/membership_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color mainVintage = const Color(0xFF8D6748);
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Tự động refresh membership khi màn hình load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      authProvider.refreshMembership();
    });
  }

  Future<void> _changeAvatar(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _isLoading = true;
        });

        // TODO: Upload ảnh lên server và cập nhật
        // final authProvider = Provider.of<AuthProvider>(context, listen: false);
        // await authProvider.updateAvatar(File(pickedFile.path));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật ảnh đại diện thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Đổi ảnh đại diện',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.camera_alt, color: mainVintage),
                title: const Text('Chụp ảnh'),
                onTap: () {
                  Navigator.pop(context);
                  _changeAvatar(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: mainVintage),
                title: const Text('Chọn từ thư viện'),
                onTap: () {
                  Navigator.pop(context);
                  _changeAvatar(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final User? user = authProvider.user;
    final userRole = user?.role?.toLowerCase();

    // Debug: In ra thông tin user
    print('=== PROFILE SCREEN DEBUG ===');
    print('User: ${user?.username}');
    print('Role: ${user?.role}');
    print('CreatedAt: ${user?.createdAt}');
    print('Email: ${user?.email}');
    print('Membership: ${user?.membership}');
    print('Membership ID: ${user?.membership?.id}');
    print('Membership Type: ${user?.membership?.type}');
    print('Membership StartDate: ${user?.membership?.startDate}');
    print('Membership EndDate: ${user?.membership?.endDate}');

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: mainVintage,
          title: const Text('Hồ sơ'),
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: const Center(child: Text('Không tìm thấy thông tin người dùng')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainVintage,
        title: const Text('Hồ sơ'),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: const Color(0xFFF5E9DA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 65,
                          backgroundColor: mainVintage,
                          child: CircleAvatar(
                            radius: 62,
                            backgroundColor: Colors.white,
                            backgroundImage: user.avatar?.url != null
                                ? NetworkImage(user.avatar!.url!)
                                : null,
                            child: user.avatar?.url == null
                                ? Icon(
                                    Icons.person,
                                    size: 80,
                                    color: Colors.grey[400],
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: mainVintage,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                              onPressed: _showAvatarOptions,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Thẻ thành viên - Chỉ hiển thị cho user, ẩn với trainer
                  if (userRole != 'trainer') ...[
                    // Hiển thị khi: có membership VÀ đã được admin xác nhận (có startDate và endDate)
                    // Bao gồm cả active (còn hạn) và expired (hết hạn)
                    user.membership != null && 
                    user.membership!.startDate != null && 
                    user.membership!.endDate != null
                        ? _buildMembershipCard(user.membership!)
                        : _buildNoMembershipCard(),
                    const SizedBox(height: 32),
                  ],

                  // Thông tin cá nhân
                  _buildSectionTitle('Thông tin cá nhân'),
                  const SizedBox(height: 16),
                  
                  _buildInfoCard(
                    icon: Icons.person_outline,
                    label: 'Họ và tên',
                    value: user.fullName ?? 'Chưa cập nhật',
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.account_circle_outlined,
                    label: 'Tên đăng nhập',
                    value: user.username,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email ?? 'Chưa cập nhật',
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.phone_outlined,
                    label: 'Số điện thoại',
                    value: user.phone ?? 'Chưa cập nhật',
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.calendar_today_outlined,
                    label: 'Ngày sinh',
                    value: user.dob != null 
                        ? _formatDate(user.dob!)
                        : 'Chưa cập nhật',
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.wc_outlined,
                    label: 'Giới tính',
                    value: user.gender ?? 'Chưa cập nhật',
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.location_on_outlined,
                    label: 'Địa chỉ',
                    value: user.address ?? 'Chưa cập nhật',
                  ),

                  const SizedBox(height: 32),

                  // Thông tin tài khoản
                  _buildSectionTitle('Thông tin tài khoản'),
                  const SizedBox(height: 16),
                  
                  _buildInfoCard(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'Vai trò',
                    value: _getRoleText(user.role ?? 'user'),
                    valueColor: mainVintage,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildInfoCard(
                    icon: Icons.check_circle_outline,
                    label: 'Trạng thái',
                    value: (user.isAccountLocked ?? false) ? 'Đã khóa' : 'Đang hoạt động',
                    valueColor: (user.isAccountLocked ?? false) ? Colors.red : Colors.green,
                  ),

                  const SizedBox(height: 32),

                  // Nút chỉnh sửa
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mainVintage,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.edit, color: Colors.white),
                      label: const Text(
                        'Chỉnh sửa thông tin',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: mainVintage,
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: mainVintage.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: mainVintage, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembershipCard(Membership membership) {
    // Kiểm tra xem thẻ còn hạn hay hết hạn
    final bool isActive = membership.endDate!.isAfter(DateTime.now());
    final Color statusColor = isActive ? Colors.green : Colors.red;
    final String statusText = isActive ? 'Đang hoạt động' : 'Đã hết hạn';
    
    // Xác định màu theo type của membership
    List<Color> gradientColors;
    String membershipType = membership.type?.toLowerCase() ?? '';
    
    if (membershipType.contains('basic')) {
      // Basic → Blue
      gradientColors = isActive 
          ? [Colors.blue[700]!, Colors.blue[500]!]
          : [Colors.red[700]!, Colors.red[500]!];
    } else if (membershipType.contains('standard')) {
      // Standard → Green
      gradientColors = isActive 
          ? [Colors.green[700]!, Colors.green[500]!]
          : [Colors.red[700]!, Colors.red[500]!];
    } else if (membershipType.contains('platinum')) {
      // Platinum → Amber/Gold
      gradientColors = isActive 
          ? [Colors.amber[700]!, Colors.amber[500]!]
          : [Colors.red[700]!, Colors.red[500]!];
    } else if (membershipType.contains('vip')) {
      // VIP → Purple
      gradientColors = isActive 
          ? [Colors.purple[700]!, Colors.purple[500]!]
          : [Colors.red[700]!, Colors.red[500]!];
    } else {
      // Default → mainVintage (brown)
      gradientColors = isActive 
          ? [mainVintage, mainVintage.withOpacity(0.7)]
          : [Colors.red[700]!, Colors.red[500]!];
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.card_membership, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'THẺ THÀNH VIÊN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            membership.type ?? 'Gói thành viên',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngày bắt đầu',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      membership.startDate != null
                          ? _formatDate(membership.startDate!)
                          : '--/--/----',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngày hết hạn',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      membership.endDate != null
                          ? _formatDate(membership.endDate!)
                          : '--/--/----',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 12),
            Text(
              'Còn ${membership.endDate!.difference(DateTime.now()).inDays} ngày',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text(
              'Đã hết hạn ${DateTime.now().difference(membership.endDate!).inDays} ngày trước',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoMembershipCard() {
    return Column(
      children: [
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MembershipScreen()),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.card_membership_outlined, size: 32, color: Colors.grey[400]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chưa có thẻ thành viên',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Đăng ký để nhận ưu đãi',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Nút refresh membership
        OutlinedButton.icon(
          onPressed: () async {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đang kiểm tra thẻ thành viên...')),
            );
            await authProvider.refreshMembership();
            if (mounted) {
              // Kiểm tra xem có membership không sau khi refresh
              if (authProvider.user?.membership != null &&
                  authProvider.user!.membership!.startDate != null &&
                  authProvider.user!.membership!.endDate != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Đã tìm thấy thẻ thành viên!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ℹ️ Chưa có thẻ thành viên. Vui lòng đợi admin xác nhận thanh toán.'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 4),
                  ),
                );
              }
            }
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Kiểm tra thẻ thành viên'),
          style: OutlinedButton.styleFrom(
            foregroundColor: mainVintage,
            side: BorderSide(color: mainVintage),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _getRoleText(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Quản trị viên';
      case 'trainer':
        return 'Huấn luyện viên';
      case 'user':
        return 'Thành viên';
      default:
        return role;
    }
  }
}
