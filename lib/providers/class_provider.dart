import 'package:flutter/material.dart';
import '../models/class.dart';
import '../services/class_service.dart';

class ClassProvider extends ChangeNotifier {
  Future<bool> registerClass(String classId, {String? token}) async {
    try {
      // Nếu có API đăng ký lớp học, gọi tại đây. Ví dụ:
      // await ClassService.registerForClass(classId, token: token);
      // Sau khi đăng ký thành công, cập nhật lại danh sách lớp đã đăng ký
      await fetchRegisteredClasses(token: token);
      return true;
    } catch (e) {
      debugPrint('registerClass error: $e');
      return false;
    }
  }
  List<GymClass> _classes = [];
  List<GymClass> get classes => _classes;

  List<GymClass> _registeredClasses = [];
  List<GymClass> get registeredClasses => _registeredClasses;
  
  List<GymClass> _trainerClasses = []; // Danh sách lớp của trainer
  List<GymClass> get trainerClasses => _trainerClasses;

  bool loading = false;

  Future<void> fetchClasses() async {
    loading = true;
    notifyListeners();
    try {
      _classes = await ClassService.fetchClasses();
    } catch (e) {
      _classes = [];
      debugPrint('fetchClasses error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRegisteredClasses({String? token}) async {
    loading = true;
    notifyListeners();
    try {
      _registeredClasses = await ClassService.fetchRegisteredClasses(token: token);
    } catch (e) {
      _registeredClasses = [];
      debugPrint('fetchRegisteredClasses error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }
  
  // Fetch classes cho trainer (chỉ lớp mà trainer phụ trách)
  Future<void> fetchTrainerClasses({required String trainerName, String? token}) async {
    loading = true;
    notifyListeners();
    try {
      _trainerClasses = await ClassService.fetchTrainerClasses(trainerName: trainerName, token: token);
      debugPrint('Fetched ${_trainerClasses.length} classes for trainer: $trainerName');
    } catch (e) {
      _trainerClasses = [];
      debugPrint('fetchTrainerClasses error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
