import 'package:dio/dio.dart';
import '../config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // 请求拦截器
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('REQUEST[${options.method}] => PATH: ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print('ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
        return handler.next(error);
      },
    ));
  }

  // 学生注册
  Future<Map<String, dynamic>> register(String studentId, String name) async {
    try {
      final response = await _dio.post('/student/register', data: {
        'student_id': studentId,
        'name': name,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 学生登录
  Future<Map<String, dynamic>> login(String studentId) async {
    try {
      final response = await _dio.post('/student/login', data: {
        'student_id': studentId,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 获取学生信息
  Future<Map<String, dynamic>> getStudent(int studentId) async {
    try {
      final response = await _dio.get('/student/$studentId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 更新学生信息
  Future<Map<String, dynamic>> updateStudent(int studentId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/student/$studentId', data: data);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 加入教室
  Future<Map<String, dynamic>> joinClassroom(int studentId) async {
    try {
      final response = await _dio.post('/classroom/join', data: {
        'student_id': studentId,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 离开教室
  Future<Map<String, dynamic>> leaveClassroom(int studentId) async {
    try {
      final response = await _dio.post('/classroom/leave', data: {
        'student_id': studentId,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 获取当前活跃教室
  Future<Map<String, dynamic>> getActiveClassroom() async {
    try {
      final response = await _dio.get('/classroom/active');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 获取所有班级列表
  Future<Map<String, dynamic>> getClassroomList() async {
    try {
      final response = await _dio.get('/classroom/list');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 获取班级详情
  Future<Map<String, dynamic>> getClassroomDetail(int classroomId) async {
    try {
      final response = await _dio.get('/classroom/$classroomId');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 获取学生统计
  Future<Map<String, dynamic>> getStudentStats(int studentId) async {
    try {
      final response = await _dio.get('/classroom/student/$studentId/stats');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response!.data;
      if (data is Map && data.containsKey('detail')) {
        return data['detail'];
      }
      return '请求失败: ${error.response!.statusCode}';
    }
    return '网络连接失败';
  }
}
