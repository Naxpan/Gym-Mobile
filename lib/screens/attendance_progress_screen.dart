import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';

class AttendanceProgressScreen extends StatefulWidget {
  final GymClass gymClass;

  const AttendanceProgressScreen({
    Key? key,
    required this.gymClass,
  }) : super(key: key);

  @override
  State<AttendanceProgressScreen> createState() => _AttendanceProgressScreenState();
}

class _AttendanceProgressScreenState extends State<AttendanceProgressScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _attendanceHistory = [];
  int _totalSessions = 0;
  int _attendedSessions = 0;
  double _attendanceRate = 0.0;

  @override
  void initState() {
    super.initState();
    _loadAttendanceData();
  }

  Future<void> _loadAttendanceData() async {
    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final token = authProvider.token;
    final userId = authProvider.user?.id;

    if (token == null || userId == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // Lấy lịch sử điểm danh của user cho lớp này
      final result = await attendanceProvider.getUserAttendanceHistory(
        classId: widget.gymClass.id,
        userId: userId,
        token: token,
      );

      if (result['success'] == true) {
        final List<dynamic> history = result['attendanceHistory'] ?? [];
        
        print('\n=== ATTENDANCE PROGRESS DEBUG ===');
        print('Raw history length: ${history.length}');
        
        // Debug: print first record
        if (history.isNotEmpty) {
          print('First record: ${history[0]}');
          print('isPresent type: ${history[0]['isPresent'].runtimeType}');
          print('isPresent value: ${history[0]['isPresent']}');
        }
        
        setState(() {
          _attendanceHistory = history.map((item) => item as Map<String, dynamic>).toList();
          _totalSessions = widget.gymClass.totalSessions;
          
          // Tính số buổi đã tham gia - xử lý nhiều kiểu dữ liệu
          _attendedSessions = _attendanceHistory.where((a) {
            final isPresent = a['isPresent'];
            // Xử lý nhiều trường hợp: boolean, string, number
            if (isPresent is bool) {
              return isPresent == true;
            } else if (isPresent is String) {
              return isPresent.toLowerCase() == 'true' || isPresent == '1';
            } else if (isPresent is int) {
              return isPresent == 1;
            }
            return false;
          }).length;
          
          _attendanceRate = _totalSessions > 0 ? (_attendedSessions / _totalSessions) * 100 : 0.0;
          _isLoading = false;
        });
        
        print('✅ Loaded ${_attendanceHistory.length} attendance records');
        print('Total sessions: $_totalSessions');
        print('Attended sessions: $_attendedSessions');
        print('Attendance rate: ${_attendanceRate.toStringAsFixed(1)}%');
        print('===========================\n');
      } else {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['error'] ?? 'Không thể tải dữ liệu'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error loading attendance data: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    final dayName = days[date.weekday % 7];
    return '$dayName, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '-';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);
    final Color accentVintage = const Color(0xFFC2B280);
    final Color lightVintage = const Color(0xFFF5E9DA);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiến độ điểm danh'),
        backgroundColor: mainVintage,
        foregroundColor: Colors.white,
      ),
      backgroundColor: lightVintage,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAttendanceData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thông tin lớp học
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [mainVintage, accentVintage],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.gymClass.className,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.gymClass.serviceName,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Thống kê tổng quan
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Tiến độ phần trăm
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 140,
                                  height: 140,
                                  child: CircularProgressIndicator(
                                    value: _attendanceRate / 100,
                                    strokeWidth: 12,
                                    backgroundColor: Colors.grey[200],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _attendanceRate >= 80
                                          ? Colors.green
                                          : _attendanceRate >= 50
                                              ? Colors.orange
                                              : Colors.red,
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${_attendanceRate.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: _attendanceRate >= 80
                                            ? Colors.green
                                            : _attendanceRate >= 50
                                                ? Colors.orange
                                                : Colors.red,
                                      ),
                                    ),
                                    const Text(
                                      'Tỷ lệ điểm danh',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Thống kê số liệu
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem(
                                  icon: Icons.event_available,
                                  label: 'Đã tham gia',
                                  value: '$_attendedSessions',
                                  color: Colors.green,
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.grey[300],
                                ),
                                _buildStatItem(
                                  icon: Icons.event_busy,
                                  label: 'Vắng mặt',
                                  value: '${_totalSessions - _attendedSessions}',
                                  color: Colors.red,
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Colors.grey[300],
                                ),
                                _buildStatItem(
                                  icon: Icons.event,
                                  label: 'Tổng số buổi',
                                  value: '$_totalSessions',
                                  color: mainVintage,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Lịch sử điểm danh
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(Icons.history, color: mainVintage, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Lịch sử điểm danh',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: mainVintage,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Danh sách buổi học
                    _attendanceHistory.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.event_busy,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Chưa có dữ liệu điểm danh',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _attendanceHistory.length,
                            itemBuilder: (context, index) {
                              final attendance = _attendanceHistory[index];
                              final sessionNumber = attendance['sessionNumber'] ?? 0;
                              final sessionDate = DateTime.parse(attendance['sessionDate']);
                              
                              // Xử lý isPresent - có thể là bool, string, hoặc int
                              final isPresentRaw = attendance['isPresent'];
                              bool isPresent = false;
                              if (isPresentRaw is bool) {
                                isPresent = isPresentRaw;
                              } else if (isPresentRaw is String) {
                                isPresent = isPresentRaw.toLowerCase() == 'true' || isPresentRaw == '1';
                              } else if (isPresentRaw is int) {
                                isPresent = isPresentRaw == 1;
                              }
                              
                              final checkinTime = attendance['checkinTime'] != null
                                  ? DateTime.parse(attendance['checkinTime'])
                                  : null;
                              final notes = attendance['notes'] ?? '';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isPresent ? Colors.green : Colors.red,
                                    width: 2,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      // Avatar buổi học
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: isPresent
                                              ? Colors.green.shade50
                                              : Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isPresent ? Colors.green : Colors.red,
                                            width: 2,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            sessionNumber.toString(),
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: isPresent ? Colors.green : Colors.red,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),

                                      // Thông tin buổi học
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Buổi $sessionNumber',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatDate(sessionDate),
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            if (isPresent && checkinTime != null) ...[
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.access_time,
                                                    size: 14,
                                                    color: Colors.grey[600],
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'Check-in: ${_formatTime(checkinTime)}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                            if (notes.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                notes,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontStyle: FontStyle.italic,
                                                  color: Colors.grey[600],
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),

                                      // Icon trạng thái
                                      Icon(
                                        isPresent ? Icons.check_circle : Icons.cancel,
                                        color: isPresent ? Colors.green : Colors.red,
                                        size: 32,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
