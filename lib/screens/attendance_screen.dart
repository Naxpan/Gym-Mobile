import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';

class AttendanceScreen extends StatefulWidget {
  final GymClass gymClass;
  final int sessionNumber;
  final DateTime sessionDate;

  const AttendanceScreen({
    Key? key,
    required this.gymClass,
    required this.sessionNumber,
    required this.sessionDate,
  }) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final Map<String, bool> _attendanceStatus = {}; // userId -> isPresent
  final Map<String, String> _attendanceNotes = {}; // userId -> notes
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final token = authProvider.token;

    setState(() {
      _isLoading = true;
    });

    // Load class members
    await attendanceProvider.loadClassMembers(widget.gymClass.id, token);
    
    // Load existing attendance for this session
    await attendanceProvider.loadSessionAttendance(
      widget.gymClass.id,
      widget.sessionNumber,
      token,
    );

    // Initialize attendance status from existing records
    final members = attendanceProvider.classMembers;
    final attendances = attendanceProvider.sessionAttendances;

    for (var member in members) {
      final attendance = attendances.firstWhere(
        (a) => a.userId == member.id && a.sessionNumber == widget.sessionNumber,
        orElse: () => attendances.first, // dummy
      );
      
      if (attendances.any((a) => a.userId == member.id && a.sessionNumber == widget.sessionNumber)) {
        _attendanceStatus[member.id] = attendance.isPresent;
        _attendanceNotes[member.id] = attendance.notes;
      } else {
        // Chưa có điểm danh, mặc định là vắng
        _attendanceStatus[member.id] = false;
        _attendanceNotes[member.id] = '';
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveAttendance() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final token = authProvider.token;

    setState(() {
      _isSaving = true;
    });

    bool allSuccess = true;
    int successCount = 0;

    // Mark attendance cho từng học viên
    for (var entry in _attendanceStatus.entries) {
      final userId = entry.key;
      final isPresent = entry.value;
      final notes = _attendanceNotes[userId] ?? '';

      final success = await attendanceProvider.markAttendance(
        classId: widget.gymClass.id,
        userId: userId,
        sessionNumber: widget.sessionNumber,
        sessionDate: widget.sessionDate,
        isPresent: isPresent,
        notes: notes,
        token: token,
      );

      if (success) {
        successCount++;
      } else {
        allSuccess = false;
      }
    }

    setState(() {
      _isSaving = false;
    });

    if (allSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text('Đã lưu điểm danh cho $successCount học viên!'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Return true và reload lại thông tin lớp học
      Navigator.pop(context, true); // Return true to indicate success
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã lưu $successCount/${_attendanceStatus.length} học viên. Một số lỗi xảy ra.'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color mainVintage = const Color(0xFF8D6748);
    final Color lightVintage = const Color(0xFFF5E9DA);
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final members = attendanceProvider.classMembers;

    return Scaffold(
      backgroundColor: lightVintage,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Điểm danh - Buổi ${widget.sessionNumber}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              _formatDate(widget.sessionDate),
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
        backgroundColor: mainVintage,
        foregroundColor: Colors.white,
        actions: [
          if (!_isSaving)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: members.isEmpty ? null : _saveAttendance,
              tooltip: 'Lưu điểm danh',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isSaving
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Đang lưu điểm danh...',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                )
              : members.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'Không có học viên nào trong lớp',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        // Header - Class info
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.gymClass.className,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: mainVintage,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.people, size: 18, color: Colors.grey[600]),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${members.length} học viên',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(Icons.event_note, size: 18, color: Colors.grey[600]),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Buổi ${widget.sessionNumber}/${widget.gymClass.totalSessions}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  // Hiển thị badge "Ngày bù" nếu là buổi makeup
                                  if (widget.gymClass.makeupSchedules != null && widget.gymClass.makeupSchedules!.containsKey(widget.sessionNumber)) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue,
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
                            ],
                          ),
                        ),

                        // Summary bar with quick actions
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Summary statistics
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildSummaryItem(
                                      'Có mặt',
                                      _attendanceStatus.values.where((v) => v == true).length,
                                      Colors.green,
                                    ),
                                    Container(
                                      height: 30,
                                      width: 1,
                                      color: Colors.grey.withOpacity(0.3),
                                    ),
                                    _buildSummaryItem(
                                      'Vắng mặt',
                                      _attendanceStatus.values.where((v) => v == false).length,
                                      Colors.red,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Quick action button
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    // Đánh dấu tất cả có mặt
                                    for (var member in members) {
                                      _attendanceStatus[member.id] = true;
                                    }
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Đã đánh dấu tất cả có mặt'),
                                      duration: Duration(seconds: 1),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.done_all, size: 18),
                                label: const Text(
                                  'Tất cả\ncó mặt',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Members list
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: members.length,
                            itemBuilder: (context, index) {
                              final member = members[index];
                              final isPresent = _attendanceStatus[member.id] ?? false;
                              
                              return _buildMemberCard(
                                member,
                                isPresent,
                                mainVintage,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
      bottomNavigationBar: members.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainVintage,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSaving ? null : _saveAttendance,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Lưu điểm danh',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildMemberCard(User member, bool isPresent, Color mainColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isPresent ? Colors.green.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
          width: isPresent ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundColor: mainColor.withOpacity(0.2),
                  child: Text(
                    _getInitial(member),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: mainColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Member info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getDisplayName(member),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (member.email != null && member.email.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          member.email,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // Attendance buttons
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPresent ? Colors.green : Colors.grey[200],
                      foregroundColor: isPresent ? Colors.white : Colors.grey[700],
                      elevation: isPresent ? 2 : 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: isPresent ? Colors.green : Colors.grey[400]!,
                          width: isPresent ? 2 : 1,
                        ),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _attendanceStatus[member.id] = true;
                      });
                    },
                    icon: Icon(
                      isPresent ? Icons.check_circle : Icons.check_circle_outline,
                      size: 20,
                    ),
                    label: const Text(
                      'Có mặt',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !isPresent ? Colors.red : Colors.grey[200],
                      foregroundColor: !isPresent ? Colors.white : Colors.grey[700],
                      elevation: !isPresent ? 2 : 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: !isPresent ? Colors.red : Colors.grey[400]!,
                          width: !isPresent ? 2 : 1,
                        ),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _attendanceStatus[member.id] = false;
                      });
                    },
                    icon: Icon(
                      !isPresent ? Icons.cancel : Icons.cancel_outlined,
                      size: 20,
                    ),
                    label: const Text(
                      'Vắng mặt',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Notes field
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                hintText: 'Ghi chú (tùy chọn)',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 13),
              maxLines: 1,
              onChanged: (value) {
                _attendanceNotes[member.id] = value;
              },
              controller: TextEditingController(text: _attendanceNotes[member.id]),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    final dayName = days[date.weekday % 7];
    
    return '$dayName, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _getInitial(User member) {
    // Thử lấy từ fullName trước
    if (member.fullName != null && member.fullName!.isNotEmpty) {
      return member.fullName!.substring(0, 1).toUpperCase();
    }
    // Nếu không có fullName, dùng username
    if (member.username.isNotEmpty) {
      return member.username.substring(0, 1).toUpperCase();
    }
    // Fallback: dùng email
    if (member.email.isNotEmpty) {
      return member.email.substring(0, 1).toUpperCase();
    }
    // Last resort
    return '?';
  }

  String _getDisplayName(User member) {
    // Thử lấy fullName trước
    if (member.fullName != null && member.fullName!.isNotEmpty) {
      return member.fullName!;
    }
    // Nếu không có fullName, dùng username
    if (member.username.isNotEmpty) {
      return member.username;
    }
    // Fallback: dùng email
    if (member.email.isNotEmpty) {
      return member.email;
    }
    // Last resort
    return 'Unknown User';
  }
}
