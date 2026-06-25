import 'package:flutter/material.dart';
import '../models/classroom.dart';
import '../models/seat.dart';
import '../services/api_service.dart';
import '../services/ws_service.dart';

class ClassroomProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final WsService _wsService = WsService();

  Classroom? _classroom;
  List<Seat> _students = [];
  List<Map<String, dynamic>> _top3 = [];
  bool _isInClass = false;
  bool _isLoading = false;
  String? _error;

  Classroom? get classroom => _classroom;
  List<Seat> get students => _students;
  List<Map<String, dynamic>> get top3 => _top3;
  bool get isInClass => _isInClass;
  bool get isLoading => _isLoading;
  int get studentCount => _students.length;
  String? get error => _error;

  Future<void> fetchActiveClassroom() async {
    try {
      final response = await _apiService.getActiveClassroom();

      if (response['code'] == 200 && response['data'] != null) {
        final data = response['data'];
        _classroom = Classroom.fromJson(data['classroom']);
        _students = (data['students'] as List)
            .map((s) => Seat.fromJson(s))
            .toList();
        _top3 = List<Map<String, dynamic>>.from(data['top3'] ?? []);
      } else {
        _classroom = null;
        _students = [];
        _top3 = [];
      }
      notifyListeners();
    } catch (e) {
      print('获取教室状态失败: $e');
    }
  }

  Future<bool> joinClassroom(int studentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.joinClassroom(studentId);

      if (response['code'] == 200) {
        _classroom = Classroom.fromJson(response['data']['classroom']);
        _isInClass = true;

        // 连接 WebSocket
        _wsService.connect(studentId, _classroom!.id);
        _wsService.onMessage = _handleWsMessage;

        await fetchActiveClassroom();

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> leaveClassroom(int studentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.leaveClassroom(studentId);

      if (response['code'] == 200) {
        _isInClass = false;
        _wsService.disconnect();
        await fetchActiveClassroom();

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void _handleWsMessage(Map<String, dynamic> message) {
    switch (message['type']) {
      case 'student_joined':
      case 'student_left':
      case 'classroom_update':
        fetchActiveClassroom();
        break;
      case 'ranking_update':
        _top3 = List<Map<String, dynamic>>.from(message['data']['top3'] ?? []);
        notifyListeners();
        break;
    }
  }

  @override
  void dispose() {
    _wsService.disconnect();
    super.dispose();
  }
}
