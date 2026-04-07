import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import các màn hình và provider
import 'providers/auth_provider.dart';
import 'providers/membership_provider.dart';
import 'providers/club_provider.dart';
import 'providers/class_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/cart_provider.dart'; // <-- Đảm bảo đã import CartProvider
import 'providers/notification_provider.dart'; // <-- THÊM NotificationProvider
import 'providers/attendance_provider.dart'; // <-- THÊM AttendanceProvider
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
// REMOVED: import 'auth_wrapper.dart'; // <-- Cần import AuthWrapper nếu bạn có nó


void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => ClassProvider()),
        ChangeNotifierProvider(create: (context) => MembershipProvider()),
        ChangeNotifierProvider(create: (context) => ClubProvider()),
        ChangeNotifierProvider(create: (context) => PaymentProvider()),
        // --- SỬA LỖI: ĐĂNG KÝ CARTPROVIDER ---
        ChangeNotifierProvider(create: (context) => CartProvider()),
        // --- THÊM NOTIFICATIONPROVIDER ---
        ChangeNotifierProvider(create: (context) => NotificationProvider()),
        // --- THÊM ATTENDANCEPROVIDER ---
        ChangeNotifierProvider(create: (context) => AttendanceProvider()),
        // --- ---
      ],
      child: const GymApp(), // Sử dụng GymApp thay vì MyApp
    ),
  );
}

class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Sử dụng Consumer để lấy AuthProvider và quyết định màn hình ban đầu
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Determine initial route based on authentication
        String initialRoute = LoginScreen.routeName;
        if (authProvider.isAuthenticated) {
          initialRoute = HomeScreen.routeName;
        }
        
        return MaterialApp(
          title: 'Gym App',
          theme: ThemeData(
            // Sử dụng màu sắc vintage tương tự như các màn hình khác
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF8D6748), // Màu nâu vintage làm seed
              brightness: Brightness.light,
              primary: const Color(0xFF8D6748), // Màu nâu đậm
              onPrimary: Colors.white,
              secondary: const Color(0xFFC2B280), // Màu vàng đất làm secondary
              onSecondary: const Color(0xFF8D6748),
              surface: const Color(0xFFF5E9DA), // Màu nền be/vàng nhạt
              onSurface: const Color(0xFF8D6748), // Màu chữ trên nền
              surfaceVariant: const Color(0xFFF5E9DA), // Màu cho input fields
              onSurfaceVariant: const Color(0xFF8D6748), // Màu label/hint
            ),
            // Bạn có thể tùy chỉnh thêm các thuộc tính theme khác ở đây
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF8D6748), // Nền AppBar màu nâu
              foregroundColor: Colors.white,      // Màu chữ và icon trên AppBar
              elevation: 4,
              titleTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            // *** FIX: Corrected ElevatedButtonThemeData usage ***
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom( // Use styleFrom here
                backgroundColor: const Color(0xFF8D6748), // Nền nút màu nâu
                foregroundColor: Colors.white, // Chữ nút màu trắng
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            // Có thể thêm text theme nếu muốn tùy chỉnh toàn bộ text style
            // textTheme: GoogleFonts.merriweatherTextTheme(...)
          ),
          // Use initialRoute instead of home to avoid AuthWrapper rebuild issues
          initialRoute: initialRoute,
          routes: {
            // Define routes MUST match the routeName static const in each screen class
            LoginScreen.routeName: (ctx) => const LoginScreen(),
            SignupScreen.routeName: (ctx) => const SignupScreen(),
            HomeScreen.routeName: (ctx) => const HomeScreen(),
          },
        );
      },
    );
  }
}

// AuthWrapper is no longer needed - removed to avoid rebuild issues
