import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/attendance_provider.dart';
import '../services/enrollment_service.dart';
import 'attendance_screen.dart';
import 'attendance_progress_screen.dart';

class ClassDetailScreen extends StatefulWidget {
  final GymClass gymClass;
  final bool isAlreadyEnrolled; // Thêm parameter để biết user đã đăng ký chưa

  const ClassDetailScreen({
    Key? key, 
    required this.gymClass,
    this.isAlreadyEnrolled = false, // Mặc định là chưa đăng ký
  }) : super(key: key);

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  final EnrollmentService _enrollmentService = EnrollmentService();
  bool _isEnrolled = false;
  bool _isCheckingEnrollment = true;
  bool _isInCart = false;
  List<Map<String, dynamic>> _fullSchedule = [];
  bool _isLoadingSchedule = true;

  @override
  void initState() {
    super.initState();
    // Nếu đã biết trước là enrolled (từ MyClassesScreen), set luôn
    if (widget.isAlreadyEnrolled) {
      setState(() {
        _isEnrolled = true;
        _isCheckingEnrollment = false;
      });
    } else {
      // Nếu không biết, mới gọi API check
      _checkEnrollment();
    }
    _checkCart();
    _loadFullSchedule();
  }

  Future<void> _loadFullSchedule() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final token = authProvider.token;
    
    print('\n=== LOADING FULL SCHEDULE ===');
    print('Class ID: ${widget.gymClass.id}');
    print('Token available: ${token != null}');

    setState(() {
      _isLoadingSchedule = true;
    });

    try {
      final result = await attendanceProvider.getClassFullSchedule(
        widget.gymClass.id,
        token,
      );

      print('API Result: $result');

      if (result['success'] == true && result['schedule'] != null) {
        final scheduleData = result['schedule'];
        print('Schedule data type: ${scheduleData.runtimeType}');
        print('Schedule data length: ${(scheduleData as List).length}');
        
        setState(() {
          _fullSchedule = List<Map<String, dynamic>>.from(scheduleData);
          _isLoadingSchedule = false;
        });
        print('✅ Loaded ${_fullSchedule.length} sessions from backend');
        
        // Debug: print first session if available
        if (_fullSchedule.isNotEmpty) {
          print('First session: ${_fullSchedule[0]}');
        }
      } else {
        print('❌ Failed to load full schedule: ${result['error']}');
        setState(() {
          _fullSchedule = []; // Ensure empty list
          _isLoadingSchedule = false;
        });
      }
    } catch (e, stackTrace) {
      print('❌ Error loading full schedule: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        _fullSchedule = []; // Ensure empty list
        _isLoadingSchedule = false;
      });
    }
  }

  void _checkCart() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    setState(() {
      _isInCart = cartProvider.items.containsKey(widget.gymClass.id);
    });
  }

  Future<void> _checkEnrollment() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.id;
    
    print('=== CHECK ENROLLMENT DEBUG ===');
    print('User ID: $userId');
    print('Current Class ID: ${widget.gymClass.id}');
    
    if (userId == null) {
      print('User ID is null, skipping enrollment check');
      setState(() {
        _isCheckingEnrollment = false;
      });
      return;
    }

    try {
      // Fetch user's enrollments
      final enrollments = await _enrollmentService.getUserEnrollments(
        userId,
        token: authProvider.token,
      );

      print('Total enrollments found: ${enrollments.length}');
      for (var enrollment in enrollments) {
        print('Enrolled class ID: ${enrollment.classId}');
      }

      // Check if user is enrolled in this class
      final enrolled = enrollments.any((enrollment) {
        final match = enrollment.classId == widget.gymClass.id;
        print('Comparing: ${enrollment.classId} == ${widget.gymClass.id} = $match');
        return match;
      });

      print('Final enrolled status: $enrolled');

      setState(() {
        _isEnrolled = enrolled;
        _isCheckingEnrollment = false;
      });
    } catch (e) {
      print('Error checking enrollment: $e');
      setState(() {
        _isCheckingEnrollment = false;
      });
    }
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);
    final Color accentVintage = const Color(0xFFC2B280);
    final Color lightVintage = const Color(0xFFF5E9DA);
    
    // Kiểm tra role của user
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();
    final isTrainer = userRole == 'trainer';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.gymClass.className),
        backgroundColor: mainVintage,
        foregroundColor: Colors.white,
      ),
      backgroundColor: lightVintage,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hình ảnh hoặc banner lớp học
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: accentVintage.withOpacity(0.2),
              ),
              child: Center(
                child: Icon(
                  Icons.fitness_center,
                  size: 80,
                  color: mainVintage.withOpacity(0.6),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tên lớp học
                  Text(
                    widget.gymClass.className,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Thông tin về slots
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'Số lượng học viên',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.gymClass.currentMembers}/${widget.gymClass.maxMembers}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: mainVintage,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: Colors.grey.withOpacity(0.3),
                        ),
                        Column(
                          children: [
                            const Text(
                              'Còn trống',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.gymClass.availableSlots}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: widget.gymClass.availableSlots > 0 ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Thông tin chi tiết
                  _buildDetailItem(
                    icon: Icons.person,
                    title: 'Huấn luyện viên',
                    content: widget.gymClass.instructorName ?? 'Chưa có HLV',
                  ),
                  _buildDetailItem(
                    icon: Icons.calendar_today,
                    title: 'Thời gian',
                    content: '${_formatDate(widget.gymClass.startDate)} - ${_formatDate(widget.gymClass.endDate)}',
                  ),
                  _buildDetailItem(
                    icon: Icons.event,
                    title: 'Số buổi',
                    content: '${_fullSchedule.where((session) {
                      final hasAttendance = session['hasAttendanceRecord'] ?? false;
                      final presentCount = session['presentCount'] ?? 0;
                      return hasAttendance && presentCount > 0;
                    }).length}/${widget.gymClass.totalSessions} buổi',
                  ),
                  if (widget.gymClass.schedule.isNotEmpty) ...[
                    _buildDetailItem(
                      icon: Icons.access_time,
                      title: 'Thời gian học',
                      content: '${widget.gymClass.schedule[0].startTime} - ${widget.gymClass.schedule[0].endTime}',
                    ),
                  ],
                  if (widget.gymClass.location != null)
                    _buildDetailItem(
                      icon: Icons.location_on,
                      title: 'Địa điểm',
                      content: widget.gymClass.location!,
                    ),
                  if (widget.gymClass.description != null) 
                    _buildDetailItem(
                      icon: Icons.info_outline,
                      title: 'Mô tả',
                      content: widget.gymClass.description!,
                    ),
                  _buildDetailItem(
                    icon: Icons.fitness_center,
                    title: 'Loại dịch vụ',
                    content: widget.gymClass.serviceName,
                  ),
                  _buildDetailItem(
                    icon: Icons.attach_money,
                    title: 'Giá',
                    content: '${widget.gymClass.price.toStringAsFixed(0)} VNĐ',
                  ),

                  const SizedBox(height: 24),

                  // Nút điểm danh cho trainer - Chỉ hiển thị với lớp đang hoạt động
                  if (isTrainer && widget.gymClass.status.toLowerCase() == 'ongoing') ...[
                    _buildAttendanceSection(context, mainVintage),
                    const SizedBox(height: 24),
                  ],

                  // Nút đăng ký - Chỉ hiển thị cho user, ẩn với trainer
                  if (!isTrainer) ...[
                    // Hiển thị nút Tiến độ điểm danh nếu đã đăng ký và thanh toán
                    if (_isEnrolled && widget.gymClass.enrollmentPaymentStatus == true)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AttendanceProgressScreen(
                                  gymClass: widget.gymClass,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.analytics_outlined, size: 24),
                          label: const Text(
                            'Tiến độ điểm danh',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    // Hiển thị thông báo nếu chỉ đăng ký chưa thanh toán
                    else if (_isEnrolled && widget.gymClass.enrollmentPaymentStatus != true)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange, width: 2),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, color: Colors.orange, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Chờ thanh toán',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    // Hiển thị nút đăng ký nếu chưa đăng ký
                    else if (_isCheckingEnrollment)
                      const Center(child: CircularProgressIndicator())
                    // Nếu đã có trong giỏ hàng, hiển thị nút Chờ thanh toán
                    else if (_isInCart)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade400, width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.access_time, color: Colors.grey.shade600, size: 24),
                            const SizedBox(width: 12),
                            Text(
                              'Chờ thanh toán',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mainVintage,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        final cartProvider = Provider.of<CartProvider>(context, listen: false);
                        
                        // Kiểm tra user đã đăng nhập chưa
                        if (authProvider.user?.id == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Vui lòng đăng nhập để đăng ký!'),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // Show confirmation dialog
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Xác nhận đăng ký'),
                            content: Text(
                              'Bạn có muốn đăng ký lớp "${widget.gymClass.className}"?\n\n'
                              'Giá: ${widget.gymClass.price.toStringAsFixed(0)} VNĐ\n'
                              'Huấn luyện viên: ${widget.gymClass.instructorName ?? "Chưa có"}',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Hủy'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  // Thêm lớp học vào giỏ để đăng ký
                                  cartProvider.addItemToCart(
                                    widget.gymClass.id,
                                    widget.gymClass.className,
                                    'class',
                                    widget.gymClass.price,
                                    description: widget.gymClass.serviceName,
                                    extraId: widget.gymClass.id, // Lưu classId để xử lý sau
                                    instructorName: widget.gymClass.instructorName,
                                    startDate: widget.gymClass.startDate.toIso8601String(),
                                    endDate: widget.gymClass.endDate.toIso8601String(),
                                  );
                                  
                                  Navigator.pop(context); // Close dialog
                                  
                                  // Cập nhật state để hiển thị nút Chờ thanh toán
                                  setState(() {
                                    _isInCart = true;
                                  });
                                  
                                  // Hiển thị thông báo thành công
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(Icons.check_circle, color: Colors.white),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text('Đã đăng ký lớp "${widget.gymClass.className}" thành công!'),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: Colors.green,
                                      duration: const Duration(seconds: 2),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  
                                  // Tự động chuyển sang giỏ hàng để thanh toán
                                  Future.delayed(const Duration(milliseconds: 500), () {
                                    if (mounted) {
                                      Navigator.of(context).pushNamed('/cart');
                                    }
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: mainVintage,
                                ),
                                child: const Text('Đăng ký'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Đăng ký',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceSection(BuildContext context, Color mainColor) {
    // Tính số buổi đã điểm danh từ _fullSchedule
    final completedSessions = _fullSchedule.where((session) {
      final hasAttendance = session['hasAttendanceRecord'] ?? false;
      final presentCount = session['presentCount'] ?? 0;
      return hasAttendance && presentCount > 0;
    }).length;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment_turned_in, color: Colors.blue.shade700, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Điểm danh lớp học',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Buổi đã điểm danh: $completedSessions/${widget.gymClass.totalSessions}',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[700],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          // Nút điểm danh học viên
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                _showSessionSelectionDialog(context, mainColor);
              },
              icon: const Icon(Icons.how_to_reg, size: 22),
              label: const Text(
                'Điểm danh học viên',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Nút xem lịch sử điểm danh
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.blue.shade700,
                side: BorderSide(color: Colors.blue.shade700, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                _showAttendanceHistory(context);
              },
              icon: const Icon(Icons.history, size: 22),
              label: const Text(
                'Xem lịch sử điểm danh',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showAttendanceHistory(BuildContext context) {
    if (_isLoadingSchedule || _fullSchedule.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đang tải dữ liệu...'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    
    // Lọc chỉ các buổi đã điểm danh
    final completedSessions = _fullSchedule.where((session) {
      final hasAttendance = session['hasAttendanceRecord'] ?? false;
      final presentCount = session['presentCount'] ?? 0;
      return hasAttendance && presentCount > 0;
    }).toList();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lịch sử điểm danh'),
        content: SizedBox(
          width: double.maxFinite,
          child: completedSessions.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(
                    child: Text(
                      'Chưa có buổi học nào được điểm danh',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: completedSessions.length,
                  itemBuilder: (context, index) {
                    final session = completedSessions[index];
                    final sessionNumber = session['sessionNumber'] as int;
                    final presentCount = session['presentCount'] ?? 0;
                    final totalStudents = session['totalStudents'] ?? 0;
                    final attendanceRate = totalStudents > 0 
                        ? ((presentCount / totalStudents) * 100).toStringAsFixed(0)
                        : '0';
                    
                    DateTime sessionDate;
                    if (session['makeupDate'] != null) {
                      sessionDate = DateTime.parse(session['makeupDate'] as String);
                    } else if (session['originalDate'] != null) {
                      sessionDate = DateTime.parse(session['originalDate'] as String);
                    } else {
                      sessionDate = DateTime.now();
                    }
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(
                            sessionNumber.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text('Buổi $sessionNumber'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatSessionDate(sessionDate),
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$presentCount/$totalStudents học viên ($attendanceRate%)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        trailing: Icon(Icons.check_circle, color: Colors.green[600]),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showSessionSelectionDialog(BuildContext context, Color mainColor) {
    // Kiểm tra xem đã load schedule từ backend chưa
    if (_isLoadingSchedule) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đang tải lịch học...'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    // Kiểm tra nếu không có schedule, hiển thị thông báo và dùng fallback
    if (_fullSchedule.isEmpty) {
      print('⚠️ Full schedule is empty, using fallback calculation');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể tải lịch học từ server, đang sử dụng lịch dự phòng...'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      _showFallbackSessionDialog(context, mainColor);
      return;
    }

    // Lấy ngày hiện tại (chỉ ngày, không có giờ)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Tạo danh sách session với ngày từ backend
    final sessionsWithDates = _fullSchedule.map((sessionData) {
      final sessionNumber = sessionData['sessionNumber'] as int;
      
      // Sử dụng makeupDate nếu có, không thì dùng originalDate
      DateTime sessionDate;
      if (sessionData['makeupDate'] != null) {
        sessionDate = DateTime.parse(sessionData['makeupDate'] as String);
      } else if (sessionData['originalDate'] != null) {
        sessionDate = DateTime.parse(sessionData['originalDate'] as String);
      } else {
        // Fallback: dùng displayDate hoặc sessionDate
        sessionDate = DateTime.parse(sessionData['displayDate'] ?? sessionData['sessionDate'] as String);
      }
      
      return {
        'number': sessionNumber,
        'date': sessionDate,
        'originalDate': sessionData['originalDate'] != null 
            ? DateTime.parse(sessionData['originalDate'] as String)
            : null,
        'makeupDate': sessionData['makeupDate'] != null 
            ? DateTime.parse(sessionData['makeupDate'] as String)
            : null,
        'isRescheduled': sessionData['isRescheduled'] ?? false,
        'hasAttendanceRecord': sessionData['hasAttendanceRecord'] ?? false,
        'presentCount': sessionData['presentCount'] ?? 0,
        'totalStudents': sessionData['totalStudents'] ?? 0,
        'status': sessionData['status'] ?? 'not_created',
      };
    }).toList();

    // Sắp xếp theo ngày tăng dần
    sessionsWithDates.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

    print('=== SESSION DATES FROM BACKEND ===');
    for (var session in sessionsWithDates) {
      print('Session ${session['number']}: ${session['date']} (isRescheduled: ${session['isRescheduled']})');
      if (session['isRescheduled'] == true) {
        print('  -> Original: ${session['originalDate']}, Makeup: ${session['makeupDate']}');
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn buổi học'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sessionsWithDates.length,
            itemBuilder: (context, index) {
              final sessionData = sessionsWithDates[index];
              final sessionNumber = sessionData['number'] as int;
              final sessionDate = sessionData['date'] as DateTime;
              final sessionDay = DateTime(sessionDate.year, sessionDate.month, sessionDate.day);
              final isRescheduled = sessionData['isRescheduled'] as bool;
              final originalDate = sessionData['originalDate'] as DateTime?;
              final hasAttendanceRecord = sessionData['hasAttendanceRecord'] as bool;
              final presentCount = sessionData['presentCount'] as int;
              final totalStudents = sessionData['totalStudents'] as int;
              
              // Xác định trạng thái buổi học
              final isPast = sessionDay.isBefore(today);
              final isToday = sessionDay.isAtSameMomentAs(today);
              final isFuture = sessionDay.isAfter(today);
              
              // Xác định màu sắc và trạng thái
              Color cardColor;
              Color borderColor;
              Color avatarColor;
              String statusText;
              bool canAttend;
              
              // Logic màu sắc mới:
              // 1. Buổi đã điểm danh (hasAttendanceRecord) → màu xanh lá
              // 2. Buổi hôm nay chưa điểm danh → màu vàng
              // 3. Buổi đã qua chưa điểm danh → màu đỏ
              // 4. Buổi sắp tới → màu xám
              
              if (hasAttendanceRecord && presentCount > 0) {
                // Buổi đã điểm danh - màu xanh lá
                cardColor = Colors.green.shade50;
                borderColor = Colors.green;
                avatarColor = Colors.green;
                statusText = 'Đã điểm danh';
                canAttend = true; // Có thể xem lại/sửa điểm danh
              } else if (isToday) {
                // Buổi hôm nay chưa điểm danh - màu vàng
                cardColor = Colors.orange.shade50;
                borderColor = Colors.orange;
                avatarColor = Colors.orange;
                statusText = 'Hôm nay';
                canAttend = true;
              } else if (isPast) {
                // Buổi đã qua chưa điểm danh - màu đỏ
                cardColor = Colors.red.shade50;
                borderColor = Colors.red;
                avatarColor = Colors.red;
                statusText = 'Đã qua';
                canAttend = false;
              } else {
                // Buổi sắp tới - màu xám
                cardColor = Colors.grey.shade100;
                borderColor = Colors.grey;
                avatarColor = Colors.grey;
                statusText = 'Sắp tới';
                canAttend = false;
              }
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: borderColor,
                    width: 2,
                  ),
                ),
                child: InkWell(
                  onTap: canAttend ? () {
                    Navigator.pop(context);
                    _navigateToAttendance(context, sessionNumber, sessionDate);
                  } : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: Row(
                      children: [
                        // Avatar
                        CircleAvatar(
                          backgroundColor: avatarColor,
                          child: Text(
                            sessionNumber.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Content (title + subtitle)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Title với badge
                              Row(
                                children: [
                                  Text(
                                    'Buổi $sessionNumber',
                                    style: TextStyle(
                                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                      color: canAttend ? Colors.black : Colors.grey,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (isRescheduled) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Ngày bù',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              
                              // Subtitle - dates and attendance info
                              Text(
                                _formatSessionDate(sessionDate),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: canAttend ? Colors.grey[600] : Colors.grey[400],
                                  fontWeight: isRescheduled ? FontWeight.bold : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Hiển thị ngày gốc nếu là buổi dạy bù
                              if (isRescheduled && originalDate != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Từ ${_formatSessionDate(originalDate)}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.orange[700],
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              // Hiển thị thông tin điểm danh nếu đã điểm danh
                              if (hasAttendanceRecord && totalStudents > 0) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Đã điểm danh: $presentCount/$totalStudents học viên',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.green[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: avatarColor,
                            borderRadius: BorderRadius.circular(12),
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
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  DateTime _calculateSessionDate(int sessionNumber) {
    // Kiểm tra xem buổi này có lịch bu không
    if (widget.gymClass.makeupSchedules != null && 
        widget.gymClass.makeupSchedules!.containsKey(sessionNumber)) {
      final makeup = widget.gymClass.makeupSchedules![sessionNumber];
      if (makeup?['date'] != null) {
        return makeup!['date'] as DateTime;
      }
    }
    
    // Tính toán ngày của buổi học dựa trên session number và schedule
    DateTime sessionDate = widget.gymClass.startDate;
    
    // Nếu có schedule, tính toán chính xác hơn
    if (widget.gymClass.schedule.isNotEmpty) {
      // Giả sử mỗi tuần có số buổi bằng số lịch trong schedule
      final sessionsPerWeek = widget.gymClass.schedule.length;
      final weeksPassed = (sessionNumber - 1) ~/ sessionsPerWeek;
      final sessionInWeek = (sessionNumber - 1) % sessionsPerWeek;
      
      sessionDate = widget.gymClass.startDate.add(Duration(days: weeksPassed * 7));
      
      // Điều chỉnh để match với dayOfWeek trong schedule
      if (sessionInWeek < widget.gymClass.schedule.length) {
        final targetDayOfWeek = widget.gymClass.schedule[sessionInWeek].dayOfWeek;
        final currentDayOfWeek = sessionDate.weekday % 7;
        final dayDiff = targetDayOfWeek - currentDayOfWeek;
        sessionDate = sessionDate.add(Duration(days: dayDiff));
      }
    } else {
      // Nếu không có schedule, ước tính mỗi buổi cách nhau 2-3 ngày
      sessionDate = widget.gymClass.startDate.add(Duration(days: (sessionNumber - 1) * 2));
    }
    
    return sessionDate;
  }

  // Fallback method khi không load được schedule từ backend
  void _showFallbackSessionDialog(BuildContext context, Color mainColor) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Tạo danh sách sessions từ 1 đến totalSessions
    final sessions = List.generate(
      widget.gymClass.totalSessions,
      (index) => index + 1,
    );

    // Tạo danh sách session với ngày được tính toán local
    final sessionsWithDates = sessions.map((sessionNumber) {
      final sessionDate = _calculateSessionDate(sessionNumber);
      return {
        'number': sessionNumber,
        'date': sessionDate,
        'originalDate': null,
        'makeupDate': null,
        'isRescheduled': widget.gymClass.makeupSchedules?.containsKey(sessionNumber) ?? false,
      };
    }).toList();

    // Sắp xếp theo ngày
    sessionsWithDates.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn buổi học'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sessionsWithDates.length,
            itemBuilder: (context, index) {
              final sessionData = sessionsWithDates[index];
              final sessionNumber = sessionData['number'] as int;
              final sessionDate = sessionData['date'] as DateTime;
              final sessionDay = DateTime(sessionDate.year, sessionDate.month, sessionDate.day);
              final isRescheduled = sessionData['isRescheduled'] as bool;
              
              // Xác định trạng thái buổi học
              final isPast = sessionDay.isBefore(today);
              final isToday = sessionDay.isAtSameMomentAs(today);
              final isFuture = sessionDay.isAfter(today);
              
              // Xác định màu sắc và trạng thái
              Color cardColor;
              Color borderColor;
              Color avatarColor;
              String statusText;
              bool canAttend;
              
              // Fallback logic: không có thông tin điểm danh từ backend
              if (isToday) {
                // Buổi hôm nay - màu vàng
                cardColor = Colors.orange.shade50;
                borderColor = Colors.orange;
                avatarColor = Colors.orange;
                statusText = 'Hôm nay';
                canAttend = true;
              } else if (isPast) {
                // Buổi đã qua - màu đỏ
                cardColor = Colors.red.shade50;
                borderColor = Colors.red;
                avatarColor = Colors.red;
                statusText = 'Đã qua';
                canAttend = false;
              } else {
                // Buổi sắp tới - màu xám
                cardColor = Colors.grey.shade100;
                borderColor = Colors.grey;
                avatarColor = Colors.grey;
                statusText = 'Sắp tới';
                canAttend = false;
              }
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: borderColor,
                    width: 2,
                  ),
                ),
                child: ListTile(
                  enabled: canAttend,
                  leading: CircleAvatar(
                    backgroundColor: avatarColor,
                    child: Text(
                      sessionNumber.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(
                        'Buổi $sessionNumber',
                        style: TextStyle(
                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                          color: canAttend ? Colors.black : Colors.grey,
                        ),
                      ),
                      if (isRescheduled) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Ngày bù',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    _formatSessionDate(sessionDate),
                    style: TextStyle(
                      fontSize: 12,
                      color: canAttend ? Colors.grey[600] : Colors.grey[400],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: avatarColor,
                      borderRadius: BorderRadius.circular(12),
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
                  onTap: canAttend ? () {
                    Navigator.pop(context);
                    _navigateToAttendance(context, sessionNumber, sessionDate);
                  } : null,
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  String _formatSessionDate(DateTime date) {
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    final dayName = days[date.weekday % 7];
    
    return '$dayName, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _navigateToAttendance(BuildContext context, int sessionNumber, DateTime sessionDate) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AttendanceScreen(
          gymClass: widget.gymClass,
          sessionNumber: sessionNumber,
          sessionDate: sessionDate,
        ),
      ),
    );

    // Nếu điểm danh thành công, reload lại thông tin lớp học
    if (result == true && mounted) {
      // Reload lại lịch học từ backend
      await _loadFullSchedule();
      
      // Trigger rebuild
      setState(() {});
      
      // Hiển thị thông báo
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật tiến độ lớp học'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5E9DA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF8D6748)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}