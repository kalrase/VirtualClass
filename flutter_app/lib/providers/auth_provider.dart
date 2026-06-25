import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Student? _student;
  bool _isLoading = false;
  String? _error;

  Student? get student => _student;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _student != null;
  String? get error => _error;

  Future<void> init() async {
    if (_storageService.isLoggedIn) {
      try {
        final response = await _apiService.getStudent(_storageService.studentId);
        if (response['code'] == 200) {
          _student = Student.fromJson(response['data']);
          notifyListeners();
        }
      } catch (e) {
        print('获取学生信息失败: $e');
      }
    }
  }

  Future<bool> login(String studentNo, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 先尝试登录
      final response = await _apiService.login(studentNo);

      if (response['code'] == 200) {
        _student = Student.fromJson(response['data']);
        await _storageService.saveLoginInfo(
          _student!.id,
          _student!.studentId,
          _student!.name,
        );
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      // 登录失败，尝试注册
      try {
        final regResponse = await _apiService.register(studentNo, name);

        if (regResponse['code'] == 200) {
          _student = Student.fromJson(regResponse['data']);
          await _storageService.saveLoginInfo(
            _student!.id,
            _student!.studentId,
            _student!.name,
          );
          _isLoading = false;
          notifyListeners();
          return true;
        }
      } catch (regError) {
        _error = regError.toString();
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> fetchStudentInfo() async {
    if (_student == null) return;

    try {
      final response = await _apiService.getStudent(_student!.id);
      if (response['code'] == 200) {
        _student = Student.fromJson(response['data']);
        notifyListeners();
      }
    } catch (e) {
      print('获取学生信息失败: $e');
    }
  }

  Future<void> logout() async {
    _student = null;
    await _storageService.clearLoginInfo();
    notifyListeners();
  }

  Future<void> updateAvatar(String base64Avatar) async {
    if (_student == null) return;

    try {
      final response = await _apiService.updateStudent(
        _student!.id,
        {'avatar': base64Avatar},
      );

      if (response['code'] == 200) {
        _student = Student.fromJson(response['data']);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
