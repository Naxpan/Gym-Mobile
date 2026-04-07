import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  final Color mainVintage = const Color(0xFF8D6748);
  // final Color mainRed = const Color(0xFFB10000); // không dùng màu đỏ
  final userName = authProvider.user?.fullName ?? authProvider.user?.username ?? 'User';
  final List<Map<String, dynamic>> items = [
      {
        'title': 'Hồ sơ',
        'onTap': () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
        },
      },
      {
        'title': 'Liên hệ',
        'onTap': () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ContactPage()),
          );
        },
      },
      {
        'title': 'Thay đổi mật khẩu',
        'onTap': () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
          );
        },
      },
      {
        'title': 'Đăng xuất',
        'onTap': () async {
          await authProvider.logout();
          Navigator.of(context).pushNamedAndRemoveUntil(LoginScreen.routeName, (Route<dynamic> route) => false);
        },
      },
    ];
    return Container(
      color: const Color(0xFFF5E9DA),
      child: Column(
        children: [
          // Header màu nâu tràn lên trên, chứa avatar, tên, Hồ sơ >
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: mainVintage,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 36),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 54, color: Colors.grey[400]),
                ),
                const SizedBox(width: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: items[0]['onTap'],
                      child: Row(
                        children: [
                          Text(
                            items[0]['title'],
                            style: TextStyle(
                              fontSize: 19,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right, color: Colors.white, size: 22),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Các mục còn lại
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
              itemCount: items.length - 1,
              separatorBuilder: (_, __) => const SizedBox(height: 18),
              itemBuilder: (context, i) {
                final idx = i + 1;
                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  elevation: 2,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: items[idx]['onTap'],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            items[idx]['title'],
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: mainVintage),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.black45),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;
  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _handleChangePassword() async {
    setState(() { _errorText = null; });
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; });
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // Gọi hàm đổi mật khẩu, cần bổ sung thực tế trong AuthProvider
    try {
      final success = await authProvider.changePassword(
        _oldPassController.text,
        _newPassController.text,
      );
      if (success) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đổi mật khẩu thành công!')),
          );
        }
      } else {
        setState(() { _errorText = 'Mật khẩu cũ không đúng hoặc có lỗi xảy ra.'; });
      }
    } catch (e) {
      setState(() { _errorText = 'Có lỗi xảy ra. Vui lòng thử lại.'; });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainVintage,
        title: const Text('Đổi mật khẩu'),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      backgroundColor: const Color(0xFFF5E9DA),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _oldPassController,
                obscureText: _obscureOldPassword,
                decoration: InputDecoration(
                  labelText: 'Mật khẩu cũ',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureOldPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () {
                      setState(() {
                        _obscureOldPassword = !_obscureOldPassword;
                      });
                    },
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Vui lòng nhập mật khẩu cũ' : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _newPassController,
                obscureText: _obscureNewPassword,
                decoration: InputDecoration(
                  labelText: 'Mật khẩu mới',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureNewPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () {
                      setState(() {
                        _obscureNewPassword = !_obscureNewPassword;
                      });
                    },
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu mới';
                  if (v.length < 6) return 'Mật khẩu phải từ 6 ký tự';
                  return null;
                },
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _confirmPassController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Xác nhận mật khẩu mới',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Vui lòng xác nhận mật khẩu mới';
                  if (v != _newPassController.text) return 'Mật khẩu xác nhận không khớp';
                  return null;
                },
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 16),
                Text(_errorText!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainVintage,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isLoading ? null : _handleChangePassword,
                  child: _isLoading
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Xác nhận', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainVintage,
        title: const Text('Thông tin phòng gym'),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      backgroundColor: const Color(0xFFF5E9DA),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fitness_center, color: mainVintage, size: 32),
                const SizedBox(width: 12),
                Text('GYM CENTER', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: mainVintage)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: Colors.black54),
                const SizedBox(width: 10),
                Expanded(child: Text('123 Đường Gym, Quận 1, TP.HCM', style: TextStyle(fontSize: 16))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.phone, color: Colors.black54),
                const SizedBox(width: 10),
                Text('0123 456 789', style: TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.email, color: Colors.black54),
                const SizedBox(width: 10),
                Text('contact@gymcenter.vn', style: TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 32),
            Text('Giờ mở cửa:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: mainVintage)),
            const SizedBox(height: 8),
            Text('Thứ 2 - Chủ nhật: 5:00 - 22:00', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 32),
            Text('Fanpage:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: mainVintage)),
            const SizedBox(height: 8),
            Text('facebook.com/gymcenter', style: TextStyle(fontSize: 16, color: Colors.blue)),
          ],
        ),
      ),
    );
  }
}
