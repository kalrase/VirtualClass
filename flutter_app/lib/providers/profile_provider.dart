import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProfileProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  int _todayDuration = 0;
  int _monthDays = 0;
  int _totalDuration = 0;
  bool _isLoading = false;

  int get todayDuration => _todayDuration;
  int get monthDays => _monthDays;
  int get totalDuration => _totalDuration;
  bool get isLoading => _isLoading;

  String get todayDurationText => _formatDuration(_todayDuration);
  String get totalDurationText => _formatDuration(_totalDuration);

  Future<void> fetchStats(int studentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.getStudentStats(studentId);

      if (response['code'] == 200) {
        final data = response['data'];
        _todayDuration = data['today_duration'] ?? 0;
        _monthDays = data['month_days'] ?? 0;
        _totalDuration = data['total_duration'] ?? 0;
      }
    } catch (e) {
      print('获取统计数据失败: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  String _formatDuration(int seconds) {
    if (seconds == 0) return '0分钟';

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours小时${minutes}分钟';
    }
    return '$minutes分钟';
  }
}
