import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../models/class.dart';
import 'class_detail_screen.dart';

class TrainerClassesScreen extends StatefulWidget {
  const TrainerClassesScreen({Key? key}) : super(key: key);

  @override
  State<TrainerClassesScreen> createState() => _TrainerClassesScreenState();
}

class _TrainerClassesScreenState extends State<TrainerClassesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTrainerClasses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTrainerClasses() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final classProvider = Provider.of<ClassProvider>(context, listen: false);
    
    // Lấy thông tin trainer đang đăng nhập
    final user = authProvider.user;
    final token = authProvider.token;

    print('=== Loading Trainer Classes ===');
    print('User ID: ${user?.id}');
    print('User fullName: ${user?.fullName}');
    print('User username: ${user?.username}');
    print('User role: ${user?.role}');

    if (user != null) {
      // Sử dụng fullName hoặc username để so sánh với instructorName
      // Ưu tiên fullName, nếu không có thì dùng username
      final trainerName = user.fullName ?? user.username;
      
      print('Searching classes with trainer name: "$trainerName"');
      
      await classProvider.fetchTrainerClasses(
        trainerName: trainerName, 
        token: token
      );
    } else {
      print('❌ User is null, cannot load trainer classes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = Provider.of<ClassProvider>(context);
    final trainerClasses = classProvider.trainerClasses;
    final isLoading = classProvider.loading;

    final Color mainVintage = const Color(0xFF8D6748);
    final Color lightVintage = const Color(0xFFF5E9DA);

    // Phân loại lớp theo trạng thái
    final now = DateTime.now();
    final ongoingClasses = trainerClasses.where((c) {
      return c.endDate.isAfter(now);
    }).toList();
    
    final completedClasses = trainerClasses.where((c) {
      return c.endDate.isBefore(now) || c.endDate.isAtSameMomentAs(now);
    }).toList();

    return Scaffold(
      backgroundColor: lightVintage,
      body: Column(
        children: [
          // Header với tabs
          Container(
            color: mainVintage,
            child: SafeArea(
              bottom: false,
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.6),
                labelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                ),
                tabs: const [
                  Tab(text: 'Đang diễn ra'),
                  Tab(text: 'Đã kết thúc'),
                ],
              ),
            ),
          ),
          // Content
          Expanded(
            child: RefreshIndicator(
                onRefresh: _loadTrainerClasses,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          // Tab Đang diễn ra
                          ongoingClasses.isEmpty
                              ? _buildEmptyState(context, 'Không có lớp đang diễn ra')
                              : ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: ongoingClasses.length,
                                  itemBuilder: (context, index) {
                                    final gymClass = ongoingClasses[index];
                                    return _buildClassCard(context, gymClass, mainVintage);
                                  },
                                ),
                          // Tab Đã kết thúc
                          completedClasses.isEmpty
                              ? _buildEmptyState(context, 'Không có lớp đã kết thúc')
                              : ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: completedClasses.length,
                                  itemBuilder: (context, index) {
                                    final gymClass = completedClasses[index];
                                    return _buildClassCard(context, gymClass, mainVintage);
                                  },
                                ),
                        ],
                      ),
              ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.class_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              message,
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
    );
  }

  Widget _buildClassCard(BuildContext context, GymClass gymClass, Color mainColor) {
    // Xác định màu status
    Color statusColor;
    String statusText;
    switch (gymClass.status.toLowerCase()) {
      case 'ongoing':
        statusColor = Colors.green;
        statusText = 'Đang diễn ra';
        break;
      case 'upcoming':
        statusColor = Colors.orange;
        statusText = 'Sắp diễn ra';
        break;
      case 'completed':
        statusColor = Colors.grey;
        statusText = 'Đã kết thúc';
        break;
      default:
        statusColor = Colors.blue;
        statusText = gymClass.status;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ClassDetailScreen(gymClass: gymClass),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Tên lớp và status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      gymClass.className,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: mainColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor, width: 1.5),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Service name
              Row(
                children: [
                  Icon(Icons.fitness_center, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    gymClass.serviceName,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Số lượng thành viên
              Row(
                children: [
                  Icon(Icons.people, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    '${gymClass.currentMembers}/${gymClass.maxMembers} thành viên',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    '${gymClass.currentSession}/${gymClass.totalSessions} buổi',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Địa điểm
              if (gymClass.location != null && gymClass.location!.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        gymClass.location!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              // Lịch học
              if (gymClass.schedule.isNotEmpty) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _formatSchedule(gymClass.schedule),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),

              // Thời gian
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.date_range, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        '${_formatDate(gymClass.startDate)} - ${_formatDate(gymClass.endDate)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14, color: mainColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatSchedule(List<ClassSchedule> schedule) {
    if (schedule.isEmpty) return 'Chưa có lịch';
    
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return schedule.map((s) {
      final dayName = days[s.dayOfWeek];
      return '$dayName: ${s.startTime}-${s.endTime}';
    }).join(', ');
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
