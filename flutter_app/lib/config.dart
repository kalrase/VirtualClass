class AppConfig {
  // API 服务器地址
  static const String apiBaseUrl = 'http://10.8.17.119:8001/api';  // 真机

  // WebSocket 地址
  static const String wsBaseUrl = 'ws://10.8.17.119:8001/ws';  // 真机

  // 应用配置
  static const String appName = '学习搭子';
  static const String appVersion = '1.0.0';

  // 班级配置
  static const int maxStudentsPerClass = 35;
  static const int gridColumns = 5;
  static const int gridRows = 7;

  // 心跳间隔（秒）
  static const int heartbeatInterval = 30;
}
