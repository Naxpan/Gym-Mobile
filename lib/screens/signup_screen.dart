import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';

// --- Models tạm thời để lưu dữ liệu giữa các bước ---
class RegistrationData {
  String? username;
  String? email;
  String? fullName;
  String? password;
  String? confirmPassword;
  String? phoneNumber;
  String? address;
  DateTime? dob; // Date of Birth
  String? gender;

  // --- Validation methods ---
  bool get step1Valid {
    return username != null && username!.isNotEmpty &&
        email != null && email!.isNotEmpty &&
        fullName != null && fullName!.isNotEmpty &&
        password != null && password!.isNotEmpty &&
        confirmPassword != null && confirmPassword!.isNotEmpty &&
        password == confirmPassword; // Mật khẩu và xác nhận mật khẩu khớp
  }

  bool get step2Valid {
    return phoneNumber != null && phoneNumber!.isNotEmpty &&
        dob != null && // Ngày sinh là bắt buộc
        gender != null && gender!.isNotEmpty; // Giới tính là bắt buộc
  }
}

class SignupScreen extends StatefulWidget {
  static const routeName = '/signup'; // Define routeName

  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  int _currentStep = 0; // 0 for Step 1 (Account Info), 1 for Step 2 (Personal Info)
  final RegistrationData _registrationData = RegistrationData(); // Lưu dữ liệu đăng ký
  bool _isLoading = false; // Loading state for the final button

  // --- Keys cho Form ---
  final GlobalKey<FormState> _step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _step2FormKey = GlobalKey<FormState>();

  // --- Controllers cho TextFields ---
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  DateTime? _selectedDob; // Biến lưu ngày sinh được chọn
  String? _selectedGender; // Biến lưu giới tính được chọn

  // --- Password visibility toggles ---
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // --- Danh sách giới tính ---
  final List<String> _genders = ['Nam', 'Nữ', 'Khác'];

  @override
  void dispose() {
    // Dispose các controller để tránh memory leaks
    _usernameController.dispose();
    _emailController.dispose();
    _fullNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // --- Hàm chuyển sang Bước 2 ---
  void _goToStep2() {
    final form = _step1FormKey.currentState;
    if (form != null && form.validate()) {
      form.save(); // Lưu dữ liệu vào _registrationData
      setState(() {
        _currentStep = 1;
      });
    }
  }

  // --- Hàm quay lại Bước 1 ---
  void _goToStep1() {
    setState(() {
      _currentStep = 0;
    });
  }

  // --- Hàm xử lý chọn Ngày sinh ---
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime.now(),
      firstDate: DateTime(1900), // Giới hạn ngày sinh
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDob) {
      setState(() {
        _selectedDob = picked;
        _registrationData.dob = picked; // Cập nhật vào registration data
      });
    }
  }

  // --- Hàm submit toàn bộ form ---
  Future<void> _submitRegistration() async {
    final form = _step2FormKey.currentState;
    if (form != null && form.validate()) {
      form.save(); // Lưu dữ liệu cuối cùng vào _registrationData

      // Kiểm tra lại các trường bắt buộc của bước 1
      if (!_registrationData.step1Valid) {
        // Nếu bước 1 không hợp lệ, quay lại bước 1 và hiển thị lỗi
        _goToStep1();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete Step 1: Account Information correctly.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });


      // Map gender from Vietnamese to backend enum
      String? mappedGender;
      switch (_registrationData.gender) {
        case 'Nam':
          mappedGender = 'male';
          break;
        case 'Nữ':
          mappedGender = 'female';
          break;
        case 'Khác':
          mappedGender = 'other';
          break;
        default:
          mappedGender = null;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final registrationSuccess = await authProvider.register(
        username: _registrationData.username!,
        email: _registrationData.email!,
        fullName: _registrationData.fullName!,
        password: _registrationData.password!,
        phone: _registrationData.phoneNumber,
        address: _registrationData.address,
        dob: _registrationData.dob != null ? _registrationData.dob!.toIso8601String() : null,
        gender: mappedGender,
      );

      setState(() {
        _isLoading = false;
      });

      if (registrationSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký thành công! Vui lòng đăng nhập.'),
            backgroundColor: Colors.green,
          ),
        );
        // Chờ SnackBar hiển thị một chút rồi chuyển trang
        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký thất bại. Vui lòng kiểm tra lại thông tin.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // --- Lấy màu sắc và theme ---
  late ColorScheme _colorScheme;
  late TextTheme _textTheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = Theme.of(context).colorScheme;
    _textTheme = Theme.of(context).textTheme;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentStep == 0 ? 'Create Account' : 'Personal Information',
          style: _textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: _colorScheme.primary),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: _currentStep == 0
            ? IconButton( // Nút quay lại LoginScreen nếu đang ở bước 1
          icon: const Icon(Icons.arrow_back),
          color: _colorScheme.primary,
          onPressed: () {
            Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
          },
        )
            : IconButton( // Nút quay lại Bước 1
          icon: const Icon(Icons.arrow_back_ios),
          color: _colorScheme.primary,
          onPressed: _goToStep1,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // --- Progress Indicator ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepIndicator(1, 'Account', _currentStep >= 0, _currentStep == 0),
                _buildStepConnector(_currentStep >= 1),
                _buildStepIndicator(2, 'Personal', _currentStep >= 1, _currentStep == 1),
              ],
            ),
            const SizedBox(height: 30),

            // --- Form theo từng bước ---
            if (_currentStep == 0) _buildAccountInfoForm()
            else _buildPersonalInfoForm(),

            const SizedBox(height: 30),

            // --- Button chuyển bước hoặc submit ---
            _buildActionButton(),

            const SizedBox(height: 20),

            // --- Link Đăng nhập ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: _textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
                  },
                  child: Text(
                    'Login',
                    style: TextStyle(
                      color: _colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // --- Footer Links (Terms & Privacy) ---
            _buildFooterLinks(),
          ],
        ),
      ),
    );
  }

  // --- Widgets cho Progress Indicator ---
  Widget _buildStepIndicator(int stepNumber, String title, bool isActive, bool isCompleted) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isCompleted ? _colorScheme.primary : Colors.grey.shade300,
            shape: BoxShape.circle,
            border: Border.all(color: isCompleted ? _colorScheme.primary : Colors.grey.shade300, width: 2),
          ),
          child: Center(
            child: Text(
              stepNumber.toString(),
              style: TextStyle(
                color: isCompleted ? _colorScheme.onPrimary : Colors.grey.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: _textTheme.bodySmall?.copyWith(color: isCompleted ? _colorScheme.primary : Colors.grey.shade700)),
      ],
    );
  }

  Widget _buildStepConnector(bool isCompleted) {
    return Container(
      width: 40,
      height: 2,
      color: isCompleted ? _colorScheme.primary : Colors.grey.shade300,
    );
  }

  // --- Widgets cho Form ---
  Widget _buildAccountInfoForm() {
    return Form(
      key: _step1FormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _usernameController,
            decoration: _inputDecoration('Username', Icons.person_outline),
            keyboardType: TextInputType.text,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter a username';
              return null;
            },
            onSaved: (value) => _registrationData.username = value,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _emailController,
            decoration: _inputDecoration('Email Address', Icons.email_outlined),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter your email';
              if (!RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(value)) return 'Enter a valid email';
              return null;
            },
            onSaved: (value) => _registrationData.email = value,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _fullNameController,
            decoration: _inputDecoration('Full Name', Icons.person),
            keyboardType: TextInputType.name,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter your full name';
              return null;
            },
            onSaved: (value) => _registrationData.fullName = value,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _passwordController,
            decoration: _inputDecoration('Password', Icons.lock_outline, 
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
            obscureText: _obscurePassword,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter your password';
              if (value.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
            onSaved: (value) => _registrationData.password = value,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _confirmPasswordController,
            decoration: _inputDecoration('Confirm Password', Icons.lock_reset,
              obscureText: _obscureConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
              ),
            ),
            obscureText: _obscureConfirmPassword,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please confirm your password';
              if (value != _passwordController.text) return 'Passwords do not match';
              return null;
            },
            onSaved: (value) => _registrationData.confirmPassword = value,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoForm() {
    return Form(
      key: _step2FormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _phoneController,
            decoration: _inputDecoration('Phone Number', Icons.phone_android),
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter your phone number';
              // Thêm validation cho số điện thoại nếu cần
              return null;
            },
            onSaved: (value) => _registrationData.phoneNumber = value,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _addressController,
            decoration: _inputDecoration('Address (Optional)', Icons.location_on_outlined),
            keyboardType: TextInputType.streetAddress,
            validator: (value) {
              // Address is optional, so no validation needed here unless you want to enforce format
              return null;
            },
            onSaved: (value) => _registrationData.address = value,
          ),
          const SizedBox(height: 20),
          // --- Date of Birth Field ---
          InkWell(
            onTap: () => _selectDate(context),
            child: IgnorePointer( // Để người dùng không gõ trực tiếp vào field
              child: TextFormField(
                controller: TextEditingController(
                  text: _selectedDob != null
                      ? "${_selectedDob!.day}/${_selectedDob!.month}/${_selectedDob!.year}"
                      : '',
                ),
                decoration: _inputDecoration('Date of Birth (Required)', Icons.calendar_today, suffixIcon: Icon(Icons.calendar_today, color: _colorScheme.primary)),
                validator: (value) {
                  if (_selectedDob == null) return 'Please select your date of birth';
                  return null;
                },
                // Không cần onSaved vì đã lưu vào _registrationData.dob khi chọn date
              ),
            ),
          ),
          const SizedBox(height: 20),
          // --- Gender Dropdown ---
          DropdownButtonFormField<String>(
            value: _selectedGender,
            decoration: _inputDecoration('Gender (Required)', Icons.person_outline),
            items: _genders.map((String gender) {
              return DropdownMenuItem<String>(
                value: gender,
                child: Text(gender),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedGender = newValue;
                _registrationData.gender = newValue; // Cập nhật vào registration data
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please select your gender';
              return null;
            },
            onSaved: (value) => _registrationData.gender = value, // Lưu khi form được save
          ),
        ],
      ),
    );
  }

  // --- Input Decoration Helper ---
  InputDecoration _inputDecoration(String labelText, IconData iconData, {bool obscureText = false, Widget? suffixIcon}) {
    return InputDecoration(
      labelText: labelText,
      hintText: labelText.contains('Password') ? '********' : labelText,
      prefixIcon: Icon(iconData, color: _colorScheme.primary),
      suffixIcon: suffixIcon, // Use provided suffixIcon
      filled: true,
      fillColor: _colorScheme.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
    );
  }

  // --- Action Button ---
  Widget _buildActionButton() {
    if (_currentStep == 0) {
      // Button "Tiếp tục" ở Bước 1
      return ElevatedButton(
        onPressed: _isLoading ? null : _goToStep2,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15.0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          backgroundColor: _colorScheme.primary,
          foregroundColor: _colorScheme.onPrimary,
          elevation: 5,
        ),
        child: Text('Continue', style: _textTheme.titleLarge?.copyWith(color: _colorScheme.onPrimary)),
      );
    } else {
      // Button "Tạo Tài Khoản" ở Bước 2
      return ElevatedButton(
        onPressed: _isLoading ? null : _submitRegistration,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15.0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          backgroundColor: _colorScheme.primary,
          foregroundColor: _colorScheme.onPrimary,
          elevation: 5,
        ),
        child: _isLoading
            ? SizedBox(
          height: 24, width: 24,
          child: CircularProgressIndicator(color: _colorScheme.onPrimary, strokeWidth: 2.5),
        )
            : Text('Create Account', style: _textTheme.titleLarge?.copyWith(color: _colorScheme.onPrimary)),
      );
    }
  }

  // --- Footer Links ---
  Widget _buildFooterLinks() {
    return Column(
      children: [
        Text(
          'By proceeding, you agree to our',
          style: _textTheme.bodySmall?.copyWith(color: _colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () { /* TODO: Navigate to Terms of Service */ },
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0,0)),
              child: Text('Terms of Service', style: TextStyle(color: _colorScheme.primary, fontWeight: FontWeight.bold)),
            ),
            Text(' and ', style: _textTheme.bodySmall?.copyWith(color: _colorScheme.onSurfaceVariant)),
            TextButton(
              onPressed: () { /* TODO: Navigate to Privacy Policy */ },
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0,0)),
              child: Text('Privacy Policy', style: TextStyle(color: _colorScheme.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ],
    );
  }
}
