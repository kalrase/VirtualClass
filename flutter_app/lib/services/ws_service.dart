import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config.dart';

class WsService {
  static final WsService _instance = WsService._internal();
  factory WsService() => _instance;

  WebSocketChannel? _channel;
  Timer? _heartbeatTimer;
  bool _isConnected = false;
  int _studentId = 0;
  int _classroomId = 0;

  // 消息回调
  Function(Map<String, dynamic>)? onMessage;
  Function()? onConnected;
  Function()? onDisconnected;

  WsService._internal();

  bool get isConnected => _isConnected;

  void connect(int studentId, int classroomId) {
    _studentId = studentId;
    _classroomId = classroomId;

    final wsUrl = '${AppConfig.wsBaseUrl}/student/$studentId/$classroomId';

    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _channel!.stream.listen(
        (message) {
          final data = jsonDecode(message);
          _handleMessage(data);
        },
        onDone: () {
          _isConnected = false;
          onDisconnected?.call();
          _stopHeartbeat();
          // 尝试重连
          _reconnect();
        },
        onError: (error) {
          print('WebSocket 错误: $error');
          _isConnected = false;
          onDisconnected?.call();
        },
      );

      _isConnected = true;
      onConnected?.call();
      _startHeartbeat();
    } catch (e) {
      print('WebSocket 连接失败: $e');
      _reconnect();
    }
  }

  void disconnect() {
    _stopHeartbeat();
    _channel?.sink.close();
    _channel = null;
    _isConnected = false;
  }

  void sendMessage(Map<String, dynamic> message) {
    if (_isConnected && _channel != null) {
      _channel!.sink.add(jsonEncode(message));
    }
  }

  void _handleMessage(Map<String, dynamic> message) {
    final type = message['type'];

    switch (type) {
      case 'heartbeat_ack':
        // 心跳响应，不做处理
        break;
      case 'student_joined':
      case 'student_left':
      case 'classroom_update':
      case 'ranking_update':
      case 'chat_message':
        onMessage?.call(message);
        break;
      default:
        print('未知消息类型: $type');
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(
      Duration(seconds: AppConfig.heartbeatInterval),
      (timer) {
        if (_isConnected) {
          sendMessage({'type': 'heartbeat'});
        }
      },
    );
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!_isConnected && _studentId > 0 && _classroomId > 0) {
        print('尝试重新连接...');
        connect(_studentId, _classroomId);
      }
    });
  }
}
