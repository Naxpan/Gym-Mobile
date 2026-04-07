import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../models/class.dart';
import '../models/schedule_change_request.dart';
import '../services/schedule_change_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final Color mainVintage = const Color(0xFF8D6748);
  bool _isLoading = true;
  List<GymClass> _registeredClasses = [];
  List<ScheduleChangeRequest> _makeupSchedules = []; // Lịch bù đã được duyệt
  Map<String, List<DateTime>> _cancelledOriginalDates = {}; // Các buổi bị hủy
  String _errorMessage = '';

  // Tuần hiện tại
  DateTime _currentWeekStart = _getWeekStart(DateTime.now());

  // Lấy ngày đầu tuần (thứ 2)
  static DateTime _getWeekStart(DateTime date) {
    final int weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }

  // Helper function để so sánh ngày (chỉ năm-tháng-ngày, bỏ qua giờ)
  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }

  // Danh sách các ngày trong tuần
  final List<String> _weekDayNames = [
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRegisteredClasses();
    });
  }

  Future<void> _loadRegisteredClasses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final classProvider = Provider.of<ClassProvider>(context, listen: false);

      final token = authProvider.token;
      final user = authProvider.user;
      final userRole = user?.role?.toLowerCase();

      print('=== LOAD REGISTERED CLASSES DEBUG ===');
      print('User: ${user?.username}');
      print('User role: ${user?.role}');
      print('User role (lowercase): $userRole');
      print('Token exists: ${token != null}');

      if (token == null) {
        setState(() {
          _errorMessage = 'Vui lòng đăng nhập để xem lịch trình';
          _isLoading = false;
        });
        return;
      }

      // Kiểm tra role
      if (userRole == 'trainer') {
        print('✅ User is TRAINER - Loading trainer classes');
        print('Trainer name: ${user!.fullName ?? user.username}');
        // Trainer: Lấy danh sách lớp phụ trách
        final trainerName = user.fullName ?? user.username;
        await classProvider.fetchTrainerClasses(
            trainerName: trainerName,
            token: token
        );

        // Lấy tất cả lớp của trainer (không cần filter theo payment)
        _registeredClasses = classProvider.trainerClasses;
        print('✅ Loaded ${_registeredClasses.length} trainer classes');
        print('Trainer classes: ${_registeredClasses.map((c) => c.className).join(", ")}');

        // Lấy lịch bù đã được duyệt
        _makeupSchedules = await ScheduleChangeService.getApprovedMakeupSchedules(
          token: token,
        );
        print('Loaded ${_makeupSchedules.length} makeup schedules');

        // Lấy danh sách các buổi bị hủy
        _cancelledOriginalDates = await ScheduleChangeService.getCancelledOriginalDates(
          token: token,
        );
        print('Loaded cancelled dates for ${_cancelledOriginalDates.length} classes');
      } else {
        print('⚠️  User is NOT TRAINER (role: $userRole) - Loading user registered classes');
        // User: Lấy danh sách lớp đã đăng ký và được xác nhận thanh toán
        await classProvider.fetchRegisteredClasses(token: token);

        // Lọc chỉ lấy các lớp đã thanh toán (paymentStatus = true)
        final allClasses = classProvider.registeredClasses;
        _registeredClasses = allClasses
            .where((gymClass) => gymClass.enrollmentPaymentStatus == true)
            .toList();

        print('✅ Loaded ${_registeredClasses.length} paid classes');
        print('User classes: ${_registeredClasses.map((c) => c.className).join(", ")}');

        // Lấy lịch bù cho các lớp user đã đăng ký
        if (_registeredClasses.isNotEmpty) {
          final classIds = _registeredClasses.map((c) => c.id).toList();
          _makeupSchedules = await ScheduleChangeService.getApprovedMakeupSchedulesForClasses(
            token: token,
            classIds: classIds,
          );
          print('Loaded ${_makeupSchedules.length} makeup schedules for user');

          _cancelledOriginalDates = await ScheduleChangeService.getCancelledOriginalDatesForClasses(
            token: token,
            classIds: classIds,
          );
          print('Loaded cancelled dates for ${_cancelledOriginalDates.length} user classes');
        }
      }
    } catch (e) {
      print('Error loading registered classes: $e');
      setState(() {
        _errorMessage = 'Không thể tải danh sách lớp học: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Lấy các buổi học cho cả tuần (bao gồm lịch gốc và lịch bù)
  Map<int, List<Map<String, dynamic>>> _getSessionsForWeek() {
    Map<int, List<Map<String, dynamic>>> weekSessions = {
      0: [], // Monday
      1: [], // Tuesday
      2: [], // Wednesday
      3: [], // Thursday
      4: [], // Friday
      5: [], // Saturday
      6: [], // Sunday
    };

    print('=== PARSING SCHEDULE DEBUG ===');
    print('Total registered classes: ${_registeredClasses.length}');
    print('Total makeup schedules: ${_makeupSchedules.length}');

    final weekStart = _currentWeekStart;
    final weekEnd = _currentWeekStart.add(const Duration(days: 6));

    // 1. Xử lý lịch gốc từ các lớp học
    for (var gymClass in _registeredClasses) {
      print('Class: ${gymClass.className}');
      print('Start date: ${gymClass.startDate}');
      print('End date: ${gymClass.endDate}');
      print('Schedule count: ${gymClass.schedule?.length ?? 0}');

      final classStartDate = gymClass.startDate;
      final classEndDate = gymClass.endDate;

      // Kiểm tra xem tuần hiện tại có nằm trong khoảng thời gian của lớp không
      final isClassActiveInWeek = !(classEndDate.isBefore(weekStart) ||
          classStartDate.isAfter(weekEnd));

      if (!isClassActiveInWeek) {
        print('⚠️  Class "${gymClass.className}" is not active in current week');
        print('   Class: ${_formatDate(classStartDate)} - ${_formatDate(classEndDate)}');
        print('   Week: ${_formatDate(weekStart)} - ${_formatDate(weekEnd)}');
        continue;
      }

      print('✅ Class "${gymClass.className}" is active in current week');

      if (gymClass.schedule != null && gymClass.schedule!.isNotEmpty) {
        for (var schedule in gymClass.schedule!) {
          if (schedule == null) {
            print('⚠️ Found null schedule in class "${gymClass.className}"');
            continue;
          }
          
          print('Schedule dayOfWeek: ${schedule.dayOfWeek} (type: ${schedule.dayOfWeek.runtimeType})');
          print('Schedule time: ${schedule.startTime ?? "null"} - ${schedule.endTime ?? "null"}');

          int? dayIndex;

          // Xử lý dayOfWeek dạng số (0-7) hoặc chuỗi
          if (schedule.dayOfWeek is int) {
            final dayValue = schedule.dayOfWeek as int;
            // Backend có thể trả về 0-6 hoặc 1-7
            // Nếu 0, có thể là Sunday (trong một số hệ thống)
            // Nếu 1-7, thì 1=Monday, 7=Sunday
            if (dayValue == 0) {
              // 0 = Sunday = index 6
              dayIndex = 6;
            } else if (dayValue >= 1 && dayValue <= 7) {
              // 1-7: chuyển sang 0-6
              dayIndex = dayValue - 1;
            } else {
              // Đã là 0-6, không cần chuyển đổi
              dayIndex = dayValue;
            }
          } else if (schedule.dayOfWeek is String) {
            dayIndex = _getDayIndexFromString(schedule.dayOfWeek.toString());
          }

          print('Computed dayIndex: $dayIndex');

          if (dayIndex != null && dayIndex >= 0 && dayIndex <= 6) {
            final sessionDate = _currentWeekStart.add(Duration(days: dayIndex));

            // Chỉ hiển thị nếu ngày buổi học nằm trong khoảng [startDate, endDate]
            if (sessionDate.isAfter(classStartDate.subtract(const Duration(days: 1))) &&
                sessionDate.isBefore(classEndDate.add(const Duration(days: 1)))) {
              
              // Kiểm tra xem buổi này có bị hủy không (do có lịch bù)
              final isCancelled = _cancelledOriginalDates[gymClass.id]?.any((cancelledDate) {
                return _isSameDate(cancelledDate, sessionDate);
              }) ?? false;

              // Thêm session vào danh sách (kể cả khi bị hủy, để hiển thị gạch ngang)
              weekSessions[dayIndex]!.add({
                'class': gymClass,
                'schedule': schedule,
                'type': 'regular', // Đánh dấu là lịch gốc
                'sessionDate': sessionDate,
                'isCancelled': isCancelled, // Đánh dấu nếu bị hủy
              });
              
              if (isCancelled) {
                print('⚠️  Added CANCELLED session to dayIndex $dayIndex (date: ${_formatDate(sessionDate)})');
              } else {
                print('✅ Added regular session to dayIndex $dayIndex (date: ${_formatDate(sessionDate)})');
              }
            } else {
              print('⚠️  Session date ${_formatDate(sessionDate)} is outside class period');
            }
          } else {
            print('❌ Invalid dayIndex: $dayIndex');
          }
        }
      }
    }

    // 2. Thêm các buổi học bù (makeup schedules)
    print('=== PROCESSING MAKEUP SCHEDULES ===');
    print('Total makeup schedules: ${_makeupSchedules.length}');
    
    for (var makeupRequest in _makeupSchedules) {
      if (makeupRequest.makeupSchedule == null) continue;

      final makeupDate = makeupRequest.makeupSchedule!.date;
      if (makeupDate == null) continue;

      print('📅 Checking makeup: originalDate=${_formatDate(makeupRequest.originalDate)}, makeupDate=${_formatDate(makeupDate)}, classId=${makeupRequest.classId}');

      // Kiểm tra xem lịch bù có nằm trong tuần hiện tại không
      if (makeupDate.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          makeupDate.isBefore(weekEnd.add(const Duration(days: 1)))) {
        
        final dayIndex = makeupDate.weekday - 1; // weekday: 1=Monday -> dayIndex: 0

        // Tìm class tương ứng
        final gymClass = _registeredClasses.firstWhere(
          (c) => c.id == makeupRequest.classId,
          orElse: () => _registeredClasses.first, // dummy
        );

        if (_registeredClasses.any((c) => c.id == makeupRequest.classId)) {
          // Kiểm tra xem đã có makeup session cho ngày này chưa (tránh duplicate)
          final existingMakeup = weekSessions[dayIndex]!.any((session) {
            return session['type'] == 'makeup' && 
                   session['class'].id == gymClass.id &&
                   _isSameDate(session['sessionDate'], makeupDate);
          });

          if (!existingMakeup) {
            weekSessions[dayIndex]!.add({
              'class': gymClass,
              'schedule': null, // Không có schedule cố định
              'type': 'makeup', // Đánh dấu là lịch bù
              'sessionDate': makeupDate,
              'makeupSchedule': makeupRequest.makeupSchedule,
              'makeupRequest': makeupRequest,
            });
            print('✅ Added makeup session to dayIndex $dayIndex (date: ${_formatDate(makeupDate)})');
          } else {
            print('⚠️  Duplicate makeup session skipped for dayIndex $dayIndex (date: ${_formatDate(makeupDate)})');
          }
        }
      }
    }

    print('=== WEEK SESSIONS SUMMARY ===');
    weekSessions.forEach((dayIndex, sessions) {
      print('Day $dayIndex: ${sessions.length} sessions');
    });

    // Sắp xếp theo thời gian cho mỗi ngày
    weekSessions.forEach((key, sessions) {
      sessions.sort((a, b) {
        final scheduleA = a['schedule'];
        final scheduleB = b['schedule'];
        final timeA = scheduleA?.startTime?.toString() ?? '';
        final timeB = scheduleB?.startTime?.toString() ?? '';
        return timeA.compareTo(timeB);
      });
    });

    return weekSessions;
  }

  // Helper để format ngày
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month
        .toString()
        .padLeft(2, '0')}/${date.year}';
  }

  int _getDayIndexFromString(String dayString) {
    const dayMap = {
      'monday': 0,
      'tuesday': 1,
      'wednesday': 2,
      'thursday': 3,
      'friday': 4,
      'saturday': 5,
      'sunday': 6,
    };
    return dayMap[dayString.toLowerCase()] ?? -1;
  }

  void _previousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
  }

  void _goToToday() {
    setState(() {
      _currentWeekStart = _getWeekStart(DateTime.now());
    });
  }

  bool _isCurrentWeek() {
    final today = DateTime.now();
    final todayWeekStart = _getWeekStart(today);
    return _currentWeekStart.year == todayWeekStart.year &&
        _currentWeekStart.month == todayWeekStart.month &&
        _currentWeekStart.day == todayWeekStart.day;
  }

  @override
  Widget build(BuildContext context) {
    final weekSessions = _getSessionsForWeek();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();
    final isTrainer = userRole == 'trainer';

    // Kiểm tra xem tuần này có lớp học không
    final hasClassesThisWeek = weekSessions.values.any((sessions) =>
    sessions.isNotEmpty);

    print('=== SCHEDULE SCREEN BUILD ===');
    print('_isLoading: $_isLoading');
    print('_errorMessage: $_errorMessage');
    print('_registeredClasses.length: ${_registeredClasses.length}');
    print('hasClassesThisWeek: $hasClassesThisWeek');
    print('isTrainer: $isTrainer');

    return _isLoading
        ? Container(
      color: Colors.white,
      child: const Center(child: CircularProgressIndicator()),
    )
        : _errorMessage.isNotEmpty
        ? Container(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadRegisteredClasses,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainVintage,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        : Column(
      children: [
        // Week navigation
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          color: mainVintage,
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  onPressed: _previousWeek,
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          'Tuần ${_getWeekNumber(_currentWeekStart)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_formatDateShort(
                              _currentWeekStart)} - ${_formatDateShort(
                              _currentWeekStart.add(const Duration(days: 6)))}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _nextWeek,
                  icon: const Icon(Icons.chevron_right, color: Colors.white),
                ),
              ],
            ),
          ),
        ),

        // Today button (if not current week)
        if (!_isCurrentWeek())
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.orange[100],
            child: TextButton.icon(
              onPressed: _goToToday,
              icon: Icon(Icons.today, color: mainVintage),
              label: Text(
                'Về tuần hiện tại',
                style: TextStyle(color: mainVintage),
              ),
            ),
          ),

        // Week grid
        Expanded(
          child: Container(
            color: Colors.white,
            width: double.infinity,
            child: !hasClassesThisWeek
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Không có lớp học nào',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isTrainer
                          ? 'Bạn không có lớp dạy trong tuần này'
                          : 'Bạn không có lớp học trong tuần này',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadRegisteredClasses,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: List.generate(7, (dayIndex) {
                    final date = _currentWeekStart.add(Duration(
                        days: dayIndex));
                    final sessions = weekSessions[dayIndex] ?? [];
                    final isToday = _isToday(date);

                    // Chỉ hiển thị ngày có lịch học
                    if (sessions.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return _buildDaySection(
                      _weekDayNames[dayIndex],
                      date,
                      sessions,
                      isToday,
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool _isToday(DateTime date) {
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceFirstDay = date.difference(firstDayOfYear).inDays;
    return (daysSinceFirstDay / 7).ceil() + 1;
  }

  String _formatDateShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }

  Widget _buildDaySection(String dayName, DateTime date,
      List<Map<String, dynamic>> sessions, bool isToday) {
    final primaryColor = const Color(0xFF2196F3); // Blue color thay vì vintage
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday ? primaryColor : Colors.grey[300]!,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Day header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isToday ? primaryColor : Colors.grey[100],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                // Date badge
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      date.day.toString(),
                      style: TextStyle(
                        color: isToday ? primaryColor : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                
                // Day info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isToday ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDateFull(date),
                        style: TextStyle(
                          fontSize: 14,
                          color: isToday ? Colors.white.withOpacity(0.9) : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Sessions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: sessions.map((session) {
                final gymClass = session['class'] as GymClass;
                final schedule = session['schedule'];
                final type = session['type'] as String?; // 'regular' hoặc 'makeup'
                final makeupSchedule = session['makeupSchedule'] as MakeupSchedule?;
                final makeupRequest = session['makeupRequest'] as ScheduleChangeRequest?;
                final isCancelled = session['isCancelled'] as bool? ?? false;
                return _buildSessionCard(
                  gymClass, 
                  schedule, 
                  type: type, 
                  makeupSchedule: makeupSchedule,
                  makeupRequest: makeupRequest,
                  isCancelled: isCancelled,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateFull(DateTime date) {
    const months = [
      'Th1',
      'Th2',
      'Th3',
      'Th4',
      'Th5',
      'Th6',
      'Th7',
      'Th8',
      'Th9',
      'Th10',
      'Th11',
      'Th12'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  Widget _buildSessionCard(
    GymClass gymClass, 
    dynamic schedule, {
    String? type,
    MakeupSchedule? makeupSchedule,
    ScheduleChangeRequest? makeupRequest,
    bool isCancelled = false,
  }) {
    final bool isMakeup = type == 'makeup';
    final primaryColor = isMakeup 
        ? const Color(0xFFFF9800) // Orange for makeup classes
        : isCancelled
            ? Colors.grey // Grey for cancelled classes
            : const Color(0xFF2196F3); // Blue for regular classes
    
    // Lấy thời gian
    String startTime, endTime;
    String location;
    
    if (isMakeup && makeupSchedule != null) {
      // Lịch bù: lấy từ makeupSchedule
      startTime = makeupSchedule.startTime ?? '';
      endTime = makeupSchedule.endTime ?? '';
      location = makeupSchedule.location ?? gymClass.location ?? 'Chưa có phòng';
    } else if (schedule != null) {
      // Lịch gốc: lấy từ schedule
      startTime = schedule.startTime?.toString() ?? '';
      endTime = schedule.endTime?.toString() ?? '';
      location = gymClass.location ?? 'Chưa có phòng';
    } else {
      startTime = '';
      endTime = '';
      location = gymClass.location ?? 'Chưa có phòng';
    }
    
    final timeDisplay = (startTime.isNotEmpty && endTime.isNotEmpty)
        ? '$startTime - $endTime'
        : 'Chưa có thời gian';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCancelled ? Colors.grey[100] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMakeup 
              ? Colors.orange[300]! 
              : isCancelled
                  ? Colors.grey[400]!
                  : Colors.grey[300]!,
          width: isMakeup ? 2 : 1.5,
        ),
        // Thêm highlight cho lịch bù
        boxShadow: isMakeup ? [
          BoxShadow(
            color: Colors.orange.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Opacity(
        opacity: isCancelled ? 0.5 : 1.0,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge cho lịch bù
          if (isMakeup) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_repeat, size: 14, color: Colors.orange[800]),
                  const SizedBox(width: 4),
                  Text(
                    'LỊCH BÙ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[800],
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Badge cho lớp đã hủy
          if (isCancelled) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[600]!, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cancel_outlined, size: 14, color: Colors.grey[700]),
                  const SizedBox(width: 4),
                  Text(
                    'ĐÃ HỦY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Icon(
                      isMakeup ? Icons.event_repeat : Icons.access_time,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeDisplay,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        decoration: isCancelled ? TextDecoration.lineThrough : TextDecoration.none,
                        decorationColor: Colors.white,
                        decorationThickness: 2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              
              // Class info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Class name
                    Text(
                      gymClass.className,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        decoration: isCancelled ? TextDecoration.lineThrough : TextDecoration.none,
                        decorationColor: Colors.grey[600],
                        decorationThickness: 2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    
                    // Instructor
                    Row(
                      children: [
                        Icon(Icons.person, color: primaryColor, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            gymClass.instructorName ?? "Chưa có HLV",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    
                    // Location
                    Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.orange[700], size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            location,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}