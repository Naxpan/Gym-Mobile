import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'all_classes_screen.dart';
import 'my_classes_screen.dart';
import 'trainer_classes_screen.dart'; // Tạo màn hình mới cho trainer

class ClassTabScreen extends StatefulWidget {
  const ClassTabScreen({Key? key}) : super(key: key);

  @override
  State<ClassTabScreen> createState() => _ClassTabScreenState();
}

class _ClassTabScreenState extends State<ClassTabScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();
    final isTrainer = userRole == 'trainer';
    
    // Trainer không cần TabController vì TrainerClassesScreen đã có tabs riêng
    if (!isTrainer) {
      _tabController = TabController(length: 2, vsync: this);
    }
  }

  @override
  void dispose() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();
    final isTrainer = userRole == 'trainer';
    
    if (!isTrainer) {
      _tabController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role?.toLowerCase();
    final isTrainer = userRole == 'trainer';

    // Trainer: Hiển thị trực tiếp TrainerClassesScreen (đã có tabs riêng)
    if (isTrainer) {
      return const TrainerClassesScreen();
    }

    // User: Hiển thị tabs như cũ
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lớp học'),
        backgroundColor: const Color(0xFF8D6748),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Tất cả lớp học'),
            Tab(text: 'Đã đăng ký'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          AllClassesScreen(),
          MyClassesScreen(),
        ],
      ),
    );
  }
}