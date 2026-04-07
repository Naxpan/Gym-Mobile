import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/home_screen.dart';
import '../screens/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login'; // Define routeName

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>(); // Key for form validation
  String _email = '';
  String _password = '';
  bool _isLoading = false; // Local loading state for the button
  String? _errorMessage; // Error message to display on screen
  bool _obscurePassword = true; // Password visibility toggle
  bool _rememberMe = false; // Remember login checkbox

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
      _errorMessage = null; // Clear previous error
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final loginSuccess = await authProvider.login(_email, _password, rememberMe: _rememberMe);

    print('Login success: $loginSuccess (type: ${loginSuccess.runtimeType})');
    print('Auth provider error message: ${authProvider.errorMessage}');
    print('mounted: $mounted');

    if (!mounted) {
      print('Widget not mounted, returning');
      return;
    }

    print('Checking login success: $loginSuccess == true ? ${loginSuccess == true}');
    
    if (loginSuccess) {
      // Kiểm tra role của user
      final userRole = authProvider.user?.role?.toLowerCase();
      print('User role after login: $userRole');
      
      if (userRole == 'admin') {
        // Hiển thị thông báo cho admin
        setState(() {
          _isLoading = false;
        });
        
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Thông báo'),
            content: const Text('Admin vui lòng đăng nhập bằng web'),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await authProvider.logout();
                },
                child: const Text('Đóng'),
              ),
            ],
          ),
        );
      } else {
        // User hoặc Trainer -> vào home screen
        print('Navigating to home screen for role: $userRole');
        Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
      }
    } else {
      final errorMsg = authProvider.errorMessage ?? 'Email hoặc mật khẩu không đúng.';
      print('Login failed! Setting error message: $errorMsg');
      
      setState(() {
        _isLoading = false;
        _errorMessage = errorMsg;
      });
      print('Error message set to: $_errorMessage');
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- Vintage Color Palette ---
    final ColorScheme vintageColorScheme = ColorScheme.fromSeed(
      seedColor: Colors.brown.shade400, // Màu nâu trầm làm màu chính
      brightness: Brightness.light, // Sử dụng theme sáng
      primary: Colors.brown.shade600, // Màu nút, link
      onPrimary: Colors.white, // Màu chữ trên nút
      secondary: Colors.amber.shade300, // Màu phụ, có thể dùng cho icon hoặc chi tiết
      onSecondary: Colors.brown.shade800,
      surface: Colors.brown.shade50, // Background nhẹ nhàng
      onSurface: Colors.brown.shade900, // Màu chữ chính
      surfaceVariant: Colors.brown.shade100, // Màu nền cho input fields
      onSurfaceVariant: Colors.brown.shade700, // Màu label/hint cho input fields
      error: Colors.red.shade700, // Màu lỗi trầm
    );

    // --- Vintage Text Theme (Optional: Có thể dùng font chữ cổ điển nếu có) ---
    final TextTheme vintageTextTheme = Theme.of(context).textTheme.copyWith(
      // Có thể tùy chỉnh font chữ ở đây nếu muốn, ví dụ:
      // headlineSmall: TextStyle(fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.bold),
      // titleLarge: TextStyle(fontFamily: 'Merriweather', fontWeight: FontWeight.bold),
      // bodyMedium: TextStyle(fontFamily: 'Merriweather', color: vintageColorScheme.onSurfaceVariant),

      // Hiện tại, giữ nguyên style mặc định nhưng dùng màu từ colorScheme
      headlineSmall: Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: vintageColorScheme.primary, // Tiêu đề màu nâu
      ),
      titleLarge: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: vintageColorScheme.onPrimary, // Chữ nút màu trắng
      ),
      bodyMedium: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: vintageColorScheme.onSurfaceVariant, // Chữ phụ màu nâu nhẹ
      ),
    );


    return Scaffold(
      // Có thể thêm background texture nhẹ nếu muốn
      // backgroundColor: vintageColorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Login',
          style: vintageTextTheme.headlineSmall,
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // --- Vintage Icon (Optional) ---
                Icon(
                  Icons.account_circle, // Icon người dùng cổ điển
                  size: 80,
                  color: vintageColorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Welcome Back',
                  style: vintageTextTheme.headlineMedium?.copyWith(
                    color: vintageColorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // --- Email Field ---
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'your.email@example.com',
                    prefixIcon: Icon(Icons.email_outlined, color: vintageColorScheme.primary),
                    filled: true,
                    fillColor: vintageColorScheme.surfaceVariant, // Màu nền input
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _email = value ?? '';
                  },
                ),
                const SizedBox(height: 20),

                // --- Password Field ---
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: '********',
                    prefixIcon: Icon(Icons.lock_outline, color: vintageColorScheme.primary),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: vintageColorScheme.primary,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: vintageColorScheme.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters long';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _password = value ?? '';
                  },
                ),
                const SizedBox(height: 16),

                // --- Remember Me Checkbox ---
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                      activeColor: vintageColorScheme.primary,
                    ),
                    Text(
                      'Ghi nhớ đăng nhập',
                      style: vintageTextTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // --- Error Message Display ---
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade300, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade700, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          color: Colors.red.shade700,
                          onPressed: () {
                            setState(() {
                              _errorMessage = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                // --- Forgot Password (Optional) ---
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // TODO: Implement forgot password logic
                      print('Forgot Password tapped');
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: vintageColorScheme.primary, // Link color
                    ),
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(color: vintageColorScheme.primary), // Link color
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // --- Login Button ---
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    backgroundColor: vintageColorScheme.primary, // Nút màu nâu
                    foregroundColor: vintageColorScheme.onPrimary, // Chữ nút màu trắng
                    elevation: 5,
                    shadowColor: vintageColorScheme.primary.withOpacity(0.4),
                  ),
                  child: _isLoading
                      ? SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: vintageColorScheme.onPrimary,
                      strokeWidth: 2.5,
                    ),
                  )
                      : Text(
                    'Login',
                    style: vintageTextTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 30),

                // --- Sign Up Navigation ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account?",
                      style: vintageTextTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed(SignupScreen.routeName);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: vintageColorScheme.primary, // Link màu nâu
                      ),
                      child: Text(
                        'Sign Up',
                        style: TextStyle(
                          color: vintageColorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
