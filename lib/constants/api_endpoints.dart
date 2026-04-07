class ApiEndpoints {
  // Base URL cho API
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // URL cho Android emulator

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';

  // User endpoints
  static const String user = '/users';
  static const String userProfile = '/users/profile';
  static const String changePassword = '/users/change-password';

  // Class endpoints
  static const String classes = '/classes';
  static const String enrollments = '/enrollments';

  // Payment endpoints
  static const String payments = '/payments';

  // Membership endpoints
  static const String memberships = '/memberships';
  static const String userMembership = '/memberships/user'; // GET /memberships/user/:userId

  // Attendance endpoints
  static const String attendance = '/attendance';
  static const String userAttendanceReport = '/attendance/user'; // GET /attendance/user/:userId/report
}