# BÁO CÁO ĐỒ ÁN

## ỨNG DỤNG QUẢN LÝ PHÒNG GYM

---

## 1. THÔNG TIN CHUNG

**Tên đồ án:** Ứng dụng Quản lý Phòng Gym  
**Công nghệ:** Flutter (Mobile), Node.js/Express (Backend)  
**Ngày hoàn thành:** Tháng 12/2025  
**Phiên bản:** 1.0.0

---

## 2. TỔNG QUAN DỰ ÁN

### 2.1. Mục đích

Xây dựng ứng dụng di động toàn diện để quản lý các hoạt động của phòng gym, bao gồm:

- Quản lý thành viên và hội viên
- Đăng ký và theo dõi lớp tập
- Quản lý điểm danh
- Thanh toán và giỏ hàng
- Thông báo và dịch vụ

### 2.2. Đối tượng sử dụng

- **Học viên (User):** Đăng ký lớp, xem lịch, điểm danh, thanh toán
- **Huấn luyện viên (Trainer):** Quản lý lớp học và điểm danh học viên
- **Quản trị viên (Admin):** Quản lý toàn bộ hệ thống

---

## 3. CÔNG NGHỆ SỬ DỤNG

### 3.1. Frontend (Mobile App)

- **Framework:** Flutter 3.9.2
- **Ngôn ngữ:** Dart
- **State Management:** Provider Pattern
- **UI/UX:** Material Design với theme màu vintage (nâu đất #8D6748)

### 3.2. Backend

- **Runtime:** Node.js
- **Framework:** Express.js
- **Database:** MongoDB (dự kiến)
- **API:** RESTful API

### 3.3. Thư viện chính

```yaml
Dependencies:
  - provider: ^6.1.5+1 # Quản lý state
  - http: ^1.5.0 # HTTP client
  - shared_preferences: ^2.0.0 # Lưu trữ local
  - carousel_slider: ^5.1.1 # UI carousel
  - qr_flutter: ^4.1.0 # Tạo mã QR
  - image_picker: ^1.0.7 # Chọn ảnh
  - cupertino_icons: ^1.0.8 # Icons iOS
```

---

## 4. CHỨC NĂNG CHÍNH

### 4.1. Quản lý Tài khoản

- **Đăng ký/Đăng nhập:** Xác thực người dùng với JWT token
- **Quản lý Profile:** Chỉnh sửa thông tin cá nhân, avatar
- **Phân quyền:** User, Trainer, Admin

#### Màn hình:

- [login_screen.dart](lib/screens/login_screen.dart)
- [signup_screen.dart](lib/screens/signup_screen.dart)
- [account_screen.dart](lib/screens/account_screen.dart)
- [edit_profile_screen.dart](lib/screens/edit_profile_screen.dart)
- [profile_screen.dart](lib/screens/profile_screen.dart)

### 4.2. Quản lý Lớp Học (Classes)

- **Xem danh sách lớp:** Tất cả lớp có sẵn
- **Chi tiết lớp:** Thông tin chi tiết về lớp tập
- **Đăng ký lớp:** Thêm lớp vào giỏ hàng và đăng ký
- **Lớp của tôi:** Danh sách lớp đã đăng ký
- **Lịch tập:** Xem lịch các buổi tập

#### Màn hình:

- [all_classes_screen.dart](lib/screens/all_classes_screen.dart)
- [class_detail_screen.dart](lib/screens/class_detail_screen.dart)
- [my_classes_screen.dart](lib/screens/my_classes_screen.dart)
- [class_tab_screen.dart](lib/screens/class_tab_screen.dart)
- [schedule_screen.dart](lib/screens/schedule_screen.dart)
- [trainer_classes_screen.dart](lib/screens/trainer_classes_screen.dart) - Dành cho PT

#### Model:

- [class.dart](lib/models/class.dart) - Thông tin lớp học
- [class_enrollment.dart](lib/models/class_enrollment.dart) - Đăng ký lớp

### 4.3. Quản lý Điểm danh (Attendance)

- **Điểm danh QR Code:** Quét mã QR để điểm danh
- **Lịch sử điểm danh:** Xem các buổi đã điểm danh
- **Tiến độ điểm danh:** Thống kê tỷ lệ tham gia

#### Màn hình:

- [attendance_screen.dart](lib/screens/attendance_screen.dart)
- [attendance_progress_screen.dart](lib/screens/attendance_progress_screen.dart)

#### Model & Provider:

- [attendance.dart](lib/models/attendance.dart)
- [attendance_provider.dart](lib/providers/attendance_provider.dart)

#### Backend Endpoint:

```javascript
GET /attendance/user/:userId/class/:classId
// Lấy lịch sử điểm danh của user trong một lớp
```

### 4.4. Quản lý Hội viên (Membership)

- **Các gói hội viên:** Basic, Premium, VIP, Family, Student, Group, Corporate
- **Chi tiết gói:** Xem thông tin và quyền lợi từng gói
- **Gia hạn/Nâng cấp:** Quản lý membership

#### Màn hình:

- [membership_screen.dart](lib/screens/membership_screen.dart)
- [membership_detail_screen.dart](lib/screens/membership_detail_screen.dart)

#### Model:

- [membership.dart](lib/models/membership.dart)
- [pricing_plan.dart](lib/models/pricing_plan.dart)

### 4.5. Quản lý Thanh toán

- **Giỏ hàng:** Thêm lớp/dịch vụ vào giỏ
- **Thanh toán:** Thanh toán qua QR code
- **Lịch sử thanh toán:** Xem các giao dịch

#### Màn hình:

- [cart_screen.dart](lib/screens/cart_screen.dart)
- [payment_qr_screen.dart](lib/screens/payment_qr_screen.dart)

#### Model & Provider:

- [cart_item.dart](lib/models/cart_item.dart)
- [payment.dart](lib/models/payment.dart)
- [cart_provider.dart](lib/providers/cart_provider.dart)
- [payment_provider.dart](lib/providers/payment_provider.dart)

### 4.6. Quản lý Câu lạc bộ (Clubs)

- **Danh sách club:** Xem tất cả các chi nhánh
- **Chi tiết club:** Địa chỉ, tiện ích, phòng tập

#### Màn hình:

- [all_clubs_screen.dart](lib/screens/all_clubs_screen.dart)

#### Model:

- [club.dart](lib/models/club.dart)
- [room.dart](lib/models/room.dart)
- [equipment.dart](lib/models/equipment.dart)

### 4.7. Dịch vụ (Services)

- **Danh sách dịch vụ:** PT cá nhân, massage, nutrition...
- **Chi tiết dịch vụ:** Thông tin và giá cả

#### Màn hình:

- [services_screen.dart](lib/screens/services_screen.dart)
- [service_detail_screen.dart](lib/screens/service_detail_screen.dart)

#### Model:

- [service.dart](lib/models/service.dart)
- [trainer.dart](lib/models/trainer.dart)

### 4.8. Thông báo (Notifications)

- **Danh sách thông báo:** Các thông báo từ hệ thống
- **Đánh dấu đã đọc:** Quản lý trạng thái thông báo
- **Demo notifications:** Màn hình demo

#### Màn hình:

- [notification_screen.dart](lib/screens/notification_screen.dart)
- [notification_demo_screen.dart](lib/screens/notification_demo_screen.dart)

#### Model & Provider:

- [notification.dart](lib/models/notification.dart)
- [notification_provider.dart](lib/providers/notification_provider.dart)

### 4.9. Trang chủ & Cài đặt

- **Home:** Dashboard với các tính năng chính
- **Settings:** Cài đặt ứng dụng

#### Màn hình:

- [home_screen.dart](lib/screens/home_screen.dart)
- [settings_screen.dart](lib/screens/settings_screen.dart)

---

## 5. KIẾN TRÚC HỆ THỐNG

### 5.1. Kiến trúc Frontend (Flutter)

```
lib/
├── main.dart                    # Entry point, setup Providers
├── models/                      # Data models (18 models)
│   ├── user.dart
│   ├── class.dart
│   ├── attendance.dart
│   ├── membership.dart
│   ├── payment.dart
│   └── ...
├── providers/                   # State management
│   ├── auth_provider.dart       # Xác thực
│   ├── class_provider.dart      # Quản lý lớp
│   ├── attendance_provider.dart # Điểm danh
│   ├── membership_provider.dart # Hội viên
│   ├── cart_provider.dart       # Giỏ hàng
│   ├── payment_provider.dart    # Thanh toán
│   └── notification_provider.dart
├── screens/                     # UI screens (23 screens)
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── class_detail_screen.dart
│   └── ...
├── services/                    # API services
├── widgets/                     # Reusable widgets
│   ├── class_card.dart
│   └── ...
└── constants/                   # Constants & configs
    ├── api_endpoints.dart       # API URLs
    ├── enrollment_constants.dart
    ├── pricing_plans.dart       # 12 gói membership
    └── qr_constants.dart
```

### 5.2. Pattern & Architecture

- **State Management:** Provider Pattern
- **Architecture:** MVVM (Model-View-ViewModel)
- **Network:** HTTP REST API
- **Local Storage:** SharedPreferences cho token, user info

### 5.3. Backend Structure (Node.js)

```
Backend Files:
├── backend_attendance_user_history.js      # Endpoint lịch sử điểm danh
├── backend_example_membership_notification.js
└── BACKEND_USER_ENDPOINTS_IMPLEMENTATION.js
```

**API Endpoints chính:**

```
Auth:
POST /auth/register
POST /auth/login

Classes:
GET  /classes
GET  /classes/:id
POST /classes/enroll

Attendance:
GET  /attendance/user/:userId/class/:classId
POST /attendance/checkin

Membership:
GET  /memberships
POST /memberships/subscribe

Payments:
POST /payments/create
GET  /payments/history
```

---

## 6. TÍNH NĂNG NỔI BẬT

### 6.1. Điểm danh QR Code

- Tạo mã QR cho mỗi buổi học
- Học viên quét để điểm danh tự động
- Tracking theo buổi học (sessionNumber)

### 6.2. Giỏ hàng & Thanh toán

- Thêm nhiều lớp/dịch vụ vào giỏ
- Thanh toán hàng loạt
- QR code payment integration

### 6.3. Quản lý Membership đa dạng

12 loại gói hội viên:

1. Basic Plan (299,000 VNĐ/tháng)
2. Premium Plan (599,000 VNĐ/tháng)
3. VIP Plan (999,000 VNĐ/tháng)
4. Family Plan (1,299,000 VNĐ/tháng)
5. Student Plan (199,000 VNĐ/tháng)
6. Group Plan (1,999,000 VNĐ/tháng)
7. Corporate Plan (4,999,000 VNĐ/tháng)
8. 3-Month Plan (799,000 VNĐ/3 tháng)
9. 6-Month Plan (1,499,000 VNĐ/6 tháng)
10. Annual Plan (2,499,000 VNĐ/năm)
11. Weekend Only Plan (399,000 VNĐ/tháng)
12. Trial Plan (99,000 VNĐ/1 tuần)

### 6.4. Phân quyền rõ ràng

- **User:** Đăng ký lớp, xem lịch, điểm danh
- **Trainer:** Quản lý lớp của mình, điểm danh học viên
- **Admin:** Toàn quyền quản lý

### 6.5. UI/UX Vintage Theme

- Màu chủ đạo: Nâu đất (#8D6748)
- Secondary: Vàng đất (#C2B280)
- Surface: Be nhạt (#F5E9DA)
- Phong cách cổ điển, sang trọng

---

## 7. MODELS & DATA STRUCTURE

### 7.1. Danh sách Models (18 models)

| Model                 | Mô tả                | File                                                                    |
| --------------------- | -------------------- | ----------------------------------------------------------------------- |
| User                  | Thông tin người dùng | [user.dart](lib/models/user.dart)                                       |
| Class                 | Lớp tập              | [class.dart](lib/models/class.dart)                                     |
| ClassEnrollment       | Đăng ký lớp          | [class_enrollment.dart](lib/models/class_enrollment.dart)               |
| Attendance            | Điểm danh            | [attendance.dart](lib/models/attendance.dart)                           |
| Membership            | Hội viên             | [membership.dart](lib/models/membership.dart)                           |
| PricingPlan           | Gói giá              | [pricing_plan.dart](lib/models/pricing_plan.dart)                       |
| Payment               | Thanh toán           | [payment.dart](lib/models/payment.dart)                                 |
| CartItem              | Sản phẩm giỏ hàng    | [cart_item.dart](lib/models/cart_item.dart)                             |
| Notification          | Thông báo            | [notification.dart](lib/models/notification.dart)                       |
| Club                  | Chi nhánh            | [club.dart](lib/models/club.dart)                                       |
| Room                  | Phòng tập            | [room.dart](lib/models/room.dart)                                       |
| Equipment             | Thiết bị             | [equipment.dart](lib/models/equipment.dart)                             |
| Service               | Dịch vụ              | [service.dart](lib/models/service.dart)                                 |
| Trainer               | Huấn luyện viên      | [trainer.dart](lib/models/trainer.dart)                                 |
| Feedback              | Đánh giá             | [feedback.dart](lib/models/feedback.dart)                               |
| IssueReport           | Báo cáo sự cố        | [issue_report.dart](lib/models/issue_report.dart)                       |
| MaintenanceSchedule   | Lịch bảo trì         | [maintenance_schedule.dart](lib/models/maintenance_schedule.dart)       |
| ScheduleChangeRequest | Yêu cầu đổi lịch     | [schedule_change_request.dart](lib/models/schedule_change_request.dart) |

---

## 8. SCREENS & NAVIGATION

### 8.1. Tổng quan (23 screens)

#### Authentication

1. [login_screen.dart](lib/screens/login_screen.dart) - Đăng nhập
2. [signup_screen.dart](lib/screens/signup_screen.dart) - Đăng ký

#### Main Features

3. [home_screen.dart](lib/screens/home_screen.dart) - Trang chủ
4. [all_classes_screen.dart](lib/screens/all_classes_screen.dart) - Danh sách lớp
5. [class_detail_screen.dart](lib/screens/class_detail_screen.dart) - Chi tiết lớp
6. [my_classes_screen.dart](lib/screens/my_classes_screen.dart) - Lớp của tôi
7. [class_tab_screen.dart](lib/screens/class_tab_screen.dart) - Tab lớp học
8. [schedule_screen.dart](lib/screens/schedule_screen.dart) - Lịch tập

#### Attendance

9. [attendance_screen.dart](lib/screens/attendance_screen.dart) - Điểm danh
10. [attendance_progress_screen.dart](lib/screens/attendance_progress_screen.dart) - Tiến độ

#### Membership & Payment

11. [membership_screen.dart](lib/screens/membership_screen.dart) - Gói hội viên
12. [membership_detail_screen.dart](lib/screens/membership_detail_screen.dart) - Chi tiết gói
13. [cart_screen.dart](lib/screens/cart_screen.dart) - Giỏ hàng
14. [payment_qr_screen.dart](lib/screens/payment_qr_screen.dart) - Thanh toán QR

#### Services & Clubs

15. [services_screen.dart](lib/screens/services_screen.dart) - Dịch vụ
16. [service_detail_screen.dart](lib/screens/service_detail_screen.dart) - Chi tiết dịch vụ
17. [all_clubs_screen.dart](lib/screens/all_clubs_screen.dart) - Chi nhánh

#### User Profile

18. [account_screen.dart](lib/screens/account_screen.dart) - Tài khoản
19. [profile_screen.dart](lib/screens/profile_screen.dart) - Hồ sơ
20. [edit_profile_screen.dart](lib/screens/edit_profile_screen.dart) - Sửa hồ sơ

#### Notifications

21. [notification_screen.dart](lib/screens/notification_screen.dart) - Thông báo
22. [notification_demo_screen.dart](lib/screens/notification_demo_screen.dart) - Demo

#### Trainer

23. [trainer_classes_screen.dart](lib/screens/trainer_classes_screen.dart) - Lớp của PT

#### Settings

24. [settings_screen.dart](lib/screens/settings_screen.dart) - Cài đặt

---

## 9. API INTEGRATION

### 9.1. API Configuration

File: [api_endpoints.dart](lib/constants/api_endpoints.dart)

```dart
class ApiEndpoints {
  static const String baseUrl = 'http://your-api-url.com/api';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // Classes
  static const String classes = '/classes';

  // Attendance
  static const String attendance = '/attendance';

  // Membership
  static const String memberships = '/memberships';

  // Payments
  static const String payments = '/payments';
}
```

### 9.2. HTTP Service

Sử dụng package `http: ^1.5.0` để gọi API REST

---

## 10. TESTING

### 10.1. Unit Tests

File: [widget_test.dart](test/widget_test.dart)

### 10.2. Test Coverage

- Widget tests
- Unit tests cho models
- Integration tests (dự kiến)

---

## 11. DEPLOYMENT & BUILD

### 11.1. Android Build

```bash
flutter build apk --release
flutter build appbundle --release
```

### 11.2. Configuration Files

- [build.gradle.kts](android/app/build.gradle.kts)
- [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)

---

## 12. HƯỚNG PHÁT TRIỂN

### 12.1. Tính năng mở rộng

- [ ] iOS support
- [ ] Push notifications (Firebase Cloud Messaging)
- [ ] Social login (Google, Facebook)
- [ ] Chat với trainer
- [ ] Video bài tập
- [ ] Dinh dưỡng tracking
- [ ] Thống kê fitness
- [ ] Đặt lịch PT online
- [ ] Review & rating system
- [ ] Referral program

### 12.2. Technical improvements

- [ ] Offline mode với local database (SQLite)
- [ ] Image caching
- [ ] Performance optimization
- [ ] Dark mode
- [ ] Multi-language support (i18n)
- [ ] Analytics integration
- [ ] Crash reporting (Sentry/Crashlytics)

---

## 13. KẾT LUẬN

### 13.1. Đánh giá

Đồ án đã hoàn thành một ứng dụng quản lý phòng gym với đầy đủ các tính năng:

- ✅ Quản lý người dùng và phân quyền
- ✅ Quản lý lớp học và đăng ký
- ✅ Điểm danh tự động với QR code
- ✅ Hệ thống thanh toán và giỏ hàng
- ✅ 12 gói membership đa dạng
- ✅ Thông báo và dịch vụ
- ✅ UI/UX đẹp mắt với vintage theme

### 13.2. Thành tựu

- **23 screens** hoàn chỉnh
- **18 data models** được thiết kế kỹ lưỡng
- **8 providers** quản lý state hiệu quả
- Backend API với Node.js/Express
- Kiến trúc MVVM rõ ràng, dễ mở rộng

### 13.3. Kỹ năng đạt được

- Flutter development
- State management với Provider
- RESTful API integration
- Material Design UI/UX
- Mobile app architecture
- Git version control

---

## PHỤ LỤC

### A. Cấu trúc thư mục đầy đủ

```
gym/
├── android/                 # Android native code
├── build/                   # Build outputs
├── lib/                     # Flutter source code
│   ├── assets/
│   │   └── image/          # Images
│   ├── constants/          # Constants (4 files)
│   ├── models/             # Data models (18 files)
│   ├── providers/          # State management (8 files)
│   ├── response/           # API responses
│   ├── screens/            # UI screens (23 files)
│   ├── services/           # API services
│   ├── widgets/            # Reusable widgets
│   └── main.dart           # Entry point
├── test/                   # Tests
├── analysis_options.yaml   # Dart analyzer
├── pubspec.yaml            # Dependencies
├── README.md
└── Backend files:
    ├── backend_attendance_user_history.js
    ├── backend_example_membership_notification.js
    └── BACKEND_USER_ENDPOINTS_IMPLEMENTATION.js
```

### B. Dependencies

Xem file [pubspec.yaml](pubspec.yaml) để biết chi tiết các package sử dụng.

### C. Tài liệu tham khảo

- Flutter Documentation: https://flutter.dev/docs
- Provider Package: https://pub.dev/packages/provider
- Material Design: https://material.io/design

---

**Ngày tạo báo cáo:** 25/12/2025  
**Người thực hiện:** [Tên sinh viên]  
**Lớp:** [Tên lớp]  
**Giảng viên hướng dẫn:** [Tên giảng viên]

---

_Báo cáo này được tạo tự động từ phân tích mã nguồn dự án._
