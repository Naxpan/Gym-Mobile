import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Cần cho http requests
import 'dart:convert'; // Để decode JSON
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kDebugMode; // Để kiểm tra môi trường debug

import '../models/user.dart';
import '../services/auth_service.dart' show AuthService, AuthResponse;
import '../services/membership_service.dart';


// Định nghĩa Model AuthResponse
class AuthResponse {
  final bool success;
  final String message;
  final String? token; // Token có thể null
  final User? user;   // User có thể null

  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  // Factory constructor to create an AuthResponse from JSON
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    User? parsedUser;
    if (json['user'] != null) {
      try {
        parsedUser = User.fromJson(Map<String, dynamic>.from(json['user']));
      } catch (e) {
        print("Error parsing user from JSON: $e");
      }
    } else if (json['data'] != null && json['data']['user'] != null) {
      try {
        parsedUser = User.fromJson(Map<String, dynamic>.from(json['data']['user']));
      } catch (e) {
        print("Error parsing nested user from JSON: $e");
      }
    }

    String? parsedToken = json['token']?.toString() ?? json['data']?['token']?.toString();

    // Nếu không có trường 'success', tự động nhận diện thành công nếu có token và user
    bool isSuccess = json.containsKey('success')
        ? (json['success'] ?? false)
        : (parsedToken != null && parsedToken.isNotEmpty && parsedUser != null);

    return AuthResponse(
      success: isSuccess,
      message: json['message']?.toString() ?? json['data']?['message']?.toString() ?? 'An unknown error occurred',
      token: parsedToken,
      user: parsedUser,
    );
  }
}



// --- AuthProvider ---
class AuthProvider with ChangeNotifier {
  // Private variables
  String? _token;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialLoad = true;

  // Getters
  String? get token => _token;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty && _user != null;

  // Services and keys
  final AuthService _authService = AuthService();
  final MembershipService _membershipService = MembershipService();
  final String _tokenKey = 'authToken';
  final String _userIdKey = 'userId';
  final String _userUsernameKey = 'userUsername';
  final String _userFullNameKey = 'userFullName';
  final String _userEmailKey = 'userEmail';
  final String _userPhoneKey = 'userPhone';
  final String _userAddressKey = 'userAddress';
  final String _userDobKey = 'userDob';
  final String _userGenderKey = 'userGender';
  final String _userCreatedAtKey = 'userCreatedAt';
  final String _userRoleKey = 'userRole';
  final String _userMembershipIdKey = 'userMembershipId';
  final String _userMembershipTypeKey = 'userMembershipType';
  final String _userMembershipStartDateKey = 'userMembershipStartDate';
  final String _userMembershipEndDateKey = 'userMembershipEndDate';
  final String _rememberMeKey = 'rememberMe';

  AuthProvider() {
    _loadTokenAndUser();
  }

  // Login logic
  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    _errorMessage = null;
    setLoading(true);
    final result = await _authService.login(email, password);
    setLoading(false);
    if (result['success'] == true && result['data'] != null) {
      try {
        final responseData = AuthResponse.fromJson(Map<String, dynamic>.from(result['data']));
        if (responseData.success && responseData.token != null && responseData.user != null) {
          _token = responseData.token;
          _user = responseData.user;
          
          // Debug: In ra thông tin user và role
          print("AuthProvider: Login successful.");
          print("Token: $_token");
          print("User ID: ${_user?.id}");
          print("User username: ${_user?.username}");
          print("User role: ${_user?.role}");
          print("Full user data: ${_user?.toJson()}");
          print("🔐 Remember me: $rememberMe");
          
          await _saveTokenAndUser(_token!, _user!, rememberMe: rememberMe);
          notifyListeners();
          return true;
        } else {
          _errorMessage = responseData.message;
          print("AuthProvider: Login succeeded but API response data was invalid or missing key fields: \\${responseData.message}");
          // DON'T call notifyListeners() on error
          // notifyListeners();
          return false;
        }
      } catch (e, stacktrace) {
        _errorMessage = 'Lỗi xử lý dữ liệu. Vui lòng thử lại.';
        print("AuthProvider: Error parsing login response data: $e");
        print(stacktrace);
        // DON'T call notifyListeners() on error
        // notifyListeners();
        return false;
      }
    } else {
      String errorMessage = result['message'] ?? 'Đăng nhập thất bại. Email hoặc mật khẩu không đúng.';
      _errorMessage = errorMessage;
      print("AuthProvider: Login failed. Service message: $errorMessage");
      // DON'T call notifyListeners() on error - it will rebuild AuthWrapper and dispose LoginScreen
      // notifyListeners();
      return false;
    }
  }
  
  // Đổi mật khẩu
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    setLoading(true);
    final result = await _authService.changePassword(oldPassword, newPassword, token: _token);
    setLoading(false);
    if (result['success'] == true) {
      return true;
    } else {
      print('Change password failed: \'${result['message']}\'');
      return false;
    }
  }

  // Load token and user data from SharedPreferences
  Future<void> _loadTokenAndUser() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load token và user info trước
    _token = prefs.getString(_tokenKey);
    final userId = prefs.getString(_userIdKey);
    
    // Nếu không có token, không cần kiểm tra gì cả
    if (_token == null || _token!.isEmpty) {
      print("AuthProvider: No token found, user not logged in.");
      _isInitialLoad = false;
      notifyListeners();
      return;
    }
    
    // Có token → kiểm tra remember me
    final rememberMe = prefs.getBool(_rememberMeKey) ?? false;
    
    if (!rememberMe) {
      // Nếu không có remember me, xóa tất cả và return
      print("AuthProvider: Token found but remember me is false, clearing all data.");
      await _clearTokenAndUser();
      _token = null;
      _user = null;
      _isInitialLoad = false;
      notifyListeners();
      return;
    }
    
    // Remember me = true → load user data
    print("AuthProvider: Remember me is true, loading user data.");
    final userUsername = prefs.getString(_userUsernameKey);
    final userFullName = prefs.getString(_userFullNameKey);
    final userEmail = prefs.getString(_userEmailKey);
    final userPhone = prefs.getString(_userPhoneKey); // NEW
    final userAddress = prefs.getString(_userAddressKey); // NEW
    final userDobString = prefs.getString(_userDobKey); // NEW
    final userGender = prefs.getString(_userGenderKey); // NEW
    final userCreatedAtString = prefs.getString(_userCreatedAtKey); // NEW
    final userRole = prefs.getString(_userRoleKey); // NEW
    
    // Membership fields
    final membershipId = prefs.getString(_userMembershipIdKey);
    final membershipType = prefs.getString(_userMembershipTypeKey);
    final membershipStartDateString = prefs.getString(_userMembershipStartDateKey);
    final membershipEndDateString = prefs.getString(_userMembershipEndDateKey);

    DateTime? userDob; // NEW
    if (userDobString != null) {
      userDob = DateTime.tryParse(userDobString); // NEW
    }

    DateTime? userCreatedAt; // NEW
    if (userCreatedAtString != null) {
      userCreatedAt = DateTime.tryParse(userCreatedAtString); // NEW
    }

    Membership? membership;
    if (membershipId != null && membershipType != null) {
      final DateTime? membershipStartDate = membershipStartDateString != null 
          ? DateTime.tryParse(membershipStartDateString) 
          : null;
      final DateTime? membershipEndDate = membershipEndDateString != null 
          ? DateTime.tryParse(membershipEndDateString) 
          : null;
      
      membership = Membership(
        id: membershipId,
        type: membershipType,
        startDate: membershipStartDate,
        endDate: membershipEndDate,
      );
    }

    if (
      _token != null && _token!.isNotEmpty &&
      userId != null && userId.isNotEmpty &&
      userUsername != null && userUsername.isNotEmpty &&
      userFullName != null && userFullName.isNotEmpty &&
      userEmail != null && userEmail.isNotEmpty
    ) {
      _user = User(
        id: userId,
        username: userUsername,
        email: userEmail,
        fullName: userFullName,
        phone: userPhone, // NEW
        address: userAddress, // NEW
        dob: userDob, // NEW
        gender: userGender, // NEW
        createdAt: userCreatedAt, // NEW
        role: userRole, // NEW
        membership: membership, // NEW
      );
      print("AuthProvider: Token and user loaded from preferences.");
    } else {
      _token = null;
      _user = null;
      await prefs.remove(_tokenKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_userUsernameKey);
      await prefs.remove(_userFullNameKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_userPhoneKey); // NEW
      await prefs.remove(_userAddressKey); // NEW
      await prefs.remove(_userDobKey); // NEW
      await prefs.remove(_userGenderKey); // NEW
      await prefs.remove(_userCreatedAtKey); // NEW
      await prefs.remove(_userRoleKey); // NEW
      await prefs.remove(_userMembershipIdKey); // NEW
      await prefs.remove(_userMembershipTypeKey); // NEW
      await prefs.remove(_userMembershipStartDateKey); // NEW
      await prefs.remove(_userMembershipEndDateKey); // NEW
      print("AuthProvider: No valid token or user data found in preferences. Cleared potentially stale data.");
    }
    
    _isInitialLoad = false;
    print("AuthProvider: _loadTokenAndUser completed. Calling notifyListeners()");
    notifyListeners();
  }

  // Registration logic
  Future<bool> register({
    required String username,
    required String email,
    required String fullName,
    required String password,
    String? phone,
    String? address,
    String? dob,
    String? gender,
  }) async {
    setLoading(true);
    final result = await _authService.register(
      username: username,
      email: email,
      fullName: fullName,
      password: password,
      phone: phone,
      address: address,
      dob: dob,
      gender: gender,
    );
    setLoading(false);

    // Nếu response trả về status 201 hoặc 200 thì luôn coi là đăng ký thành công
    if (result['success'] == true) {
      print("AuthProvider: Registration successful. Message: ${result['data']?['message'] ?? result['message']}");
      return true;
    } else {
      String errorMessage = result['message'] ?? 'An unknown error occurred during registration.';
      print("AuthProvider: Registration failed. Service message: $errorMessage");
      return false;
    }
  }

  // Logout logic
  Future<void> logout() async {
    setLoading(true); // Indicate loading state during logout process
    _token = null;
    _user = null;
    await _clearTokenAndUser(); // Clear token and user info from SharedPreferences
    notifyListeners(); // Notify UI about the state change (e.g., redirect to login screen)
    setLoading(false); // Reset loading state
    print("AuthProvider: User logged out.");
  }

  // Refresh membership từ backend
  Future<void> refreshMembership() async {
    if (_token == null || _user == null) {
      print('Cannot refresh membership: No user logged in');
      return;
    }
    
    try {
      print('Refreshing membership data...');
      print('User ID: ${_user!.id}');
      
      // Thử fetch user profile với userId
      final result = await _membershipService.fetchUserMembership(_token, _user!.id);
      
      if (result['success'] == true) {
        final membershipData = result['membership'];
        print('Membership data from backend: $membershipData');
        
        if (membershipData != null && membershipData is Map<String, dynamic> && membershipData.isNotEmpty) {
          // Parse membership
          final Membership newMembership = Membership.fromJson(membershipData);
          
          print('Parsed membership - ID: ${newMembership.id}, Type: ${newMembership.type}, StartDate: ${newMembership.startDate}, EndDate: ${newMembership.endDate}');
          
          // Cập nhật user với membership mới
          _user = User(
            id: _user!.id,
            username: _user!.username,
            email: _user!.email,
            fullName: _user!.fullName,
            phone: _user!.phone,
            address: _user!.address,
            dob: _user!.dob,
            gender: _user!.gender,
            role: _user!.role,
            membership: newMembership,
            avatar: _user!.avatar,
            isAccountLocked: _user!.isAccountLocked,
            lockReason: _user!.lockReason,
            lockUntil: _user!.lockUntil,
            createdAt: _user!.createdAt,
            updatedAt: _user!.updatedAt,
          );
          
          // Lưu lại vào SharedPreferences (giữ rememberMe hiện tại)
          final prefs = await SharedPreferences.getInstance();
          final currentRememberMe = prefs.getBool(_rememberMeKey) ?? false;
          await _saveTokenAndUser(_token!, _user!, rememberMe: currentRememberMe);
          
          print('✅ Membership refreshed successfully!');
          notifyListeners();
        } else {
          print('⚠️ Backend không trả về membership. User chưa có membership hoặc admin chưa xác nhận.');
        }
      } else {
        print('Failed to fetch membership: ${result['error']}');
      }
    } catch (e) {
      print('Error refreshing membership: $e');
    }
  }

  // Set loading state and notify listeners
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Save token and user data to SharedPreferences
  Future<void> _saveTokenAndUser(String token, User user, {bool rememberMe = false}) async {
  final prefs = await SharedPreferences.getInstance();
  
  // Lưu remember me flag
  await prefs.setBool(_rememberMeKey, rememberMe);
  print("💾 Saving rememberMe: $rememberMe");
  
  await prefs.setString(_tokenKey, token);
  await prefs.setString(_userIdKey, user.id);
  await prefs.setString(_userUsernameKey, user.username);
  await prefs.setString(_userFullNameKey, user.fullName);
  await prefs.setString(_userEmailKey, user.email);
  // NEW: Save additional user fields
  if (user.phone != null) await prefs.setString(_userPhoneKey, user.phone!);
  if (user.address != null) await prefs.setString(_userAddressKey, user.address!);
  if (user.dob != null) await prefs.setString(_userDobKey, user.dob!.toIso8601String());
  if (user.gender != null) await prefs.setString(_userGenderKey, user.gender!);
  if (user.createdAt != null) await prefs.setString(_userCreatedAtKey, user.createdAt!.toIso8601String());
  if (user.role != null) await prefs.setString(_userRoleKey, user.role!);
  
  // Save membership if exists
  if (user.membership != null) {
    if (user.membership!.id != null) await prefs.setString(_userMembershipIdKey, user.membership!.id!);
    if (user.membership!.type != null) await prefs.setString(_userMembershipTypeKey, user.membership!.type!);
    if (user.membership!.startDate != null) await prefs.setString(_userMembershipStartDateKey, user.membership!.startDate!.toIso8601String());
    if (user.membership!.endDate != null) await prefs.setString(_userMembershipEndDateKey, user.membership!.endDate!.toIso8601String());
  }

  print("AuthProvider: Token and user saved to preferences.");
  }

  // Clear token and user data from SharedPreferences
  Future<void> _clearTokenAndUser() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_rememberMeKey); // Remove remember me flag
  await prefs.remove(_tokenKey);
  await prefs.remove(_userIdKey);
  await prefs.remove(_userUsernameKey);
  await prefs.remove(_userFullNameKey);
  await prefs.remove(_userEmailKey);
  await prefs.remove(_userPhoneKey); // NEW
  await prefs.remove(_userAddressKey); // NEW
  await prefs.remove(_userDobKey); // NEW
  await prefs.remove(_userGenderKey); // NEW
  await prefs.remove(_userCreatedAtKey); // NEW
  await prefs.remove(_userRoleKey); // NEW
  await prefs.remove(_userMembershipIdKey); // NEW
  await prefs.remove(_userMembershipTypeKey); // NEW
  await prefs.remove(_userMembershipStartDateKey); // NEW
  await prefs.remove(_userMembershipEndDateKey); // NEW
  print("AuthProvider: Token and user cleared from preferences.");
  }
}