import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;

  late SharedPreferences _prefs;

  StorageService._internal();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // 学生ID
  int get studentId => _prefs.getInt('student_id') ?? 0;
  set studentId(int value) => _prefs.setInt('student_id', value);

  // 学号
  String get studentNo => _prefs.getString('student_no') ?? '';
  set studentNo(String value) => _prefs.setString('student_no', value);

  // 学生姓名
  String get studentName => _prefs.getString('student_name') ?? '';
  set studentName(String value) => _prefs.setString('student_name', value);

  // 是否已登录
  bool get isLoggedIn => studentId > 0;

  // 清除登录信息
  Future<void> clearLoginInfo() async {
    await _prefs.remove('student_id');
    await _prefs.remove('student_no');
    await _prefs.remove('student_name');
  }

  // 保存登录信息
  Future<void> saveLoginInfo(int id, String no, String name) async {
    await _prefs.setInt('student_id', id);
    await _prefs.setString('student_no', no);
    await _prefs.setString('student_name', name);
  }
}
