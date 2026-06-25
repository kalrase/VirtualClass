# 📚 学习搭子 - 虚拟班级学习系统

一个模拟真实教室上课体验的局域网学习系统，帮助学生养成良好的学习习惯。支持 H5 网页端和 Flutter 移动端。

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Vue](https://img.shields.io/badge/Vue-3-green)
![FastAPI](https://img.shields.io/badge/FastAPI-Python-teal)
![SQLite](https://img.shields.io/badge/SQLite-Database-lightgrey)

---

## ✨ 核心功能

| 功能 | 说明 |
|------|------|
| 🏫 虚拟教室 | 5×7 网格座位布局，最多 35 人/班，实时显示在线状态 |
| 🎯 自动分班 | 超过 35 人自动创建新班级，学生可选择加入 |
| ⏱️ 学习统计 | 今日学习时长、本月出勤天数、累计学习时长 |
| 🏆 排行榜 | Top3 学生展示金色勋章（🥇🥈🥉），实时更新 |
| 👤 个人信息 | 学号注册、头像上传、个人学习数据查看 |
| 💬 实时通信 | WebSocket 心跳保活，座位状态秒级同步 |
| 📱 多端支持 | H5 网页端 + Flutter 移动端（Android / iOS） |

---

## 🛠️ 技术栈

| 组件 | 技术 | 版本 |
|------|------|------|
| 后端框架 | Python + FastAPI | 3.x |
| 数据库 | SQLAlchemy + SQLite | - |
| 实时通信 | WebSocket | - |
| H5 前端 | Vue 3 + Vite + Pinia + Element Plus | 3.x |
| 移动端 | Flutter + Provider | 3.x |

---

## 📁 项目结构

```
VirtualClass/
├── server/                  # Python 后端服务
│   ├── app/
│   │   ├── api/             # API 路由 (student, classroom, ws)
│   │   ├── core/            # 配置、数据库连接
│   │   ├── models/          # SQLAlchemy 数据模型
│   │   └── services/        # 业务逻辑层
│   └── main.py              # FastAPI 启动入口
│
├── h5/                      # Vue 3 H5 前端
│   ├── src/
│   │   ├── api/             # HTTP 请求封装
│   │   ├── stores/          # Pinia 状态管理
│   │   └── views/           # 页面组件
│   │       ├── Login.vue    # 登录页
│   │       ├── Classroom.vue# 教室主页
│   │       ├── ClassList.vue# 班级列表
│   │       └── MyProfile.vue# 个人中心
│   └── package.json
│
├── flutter_app/             # Flutter 移动端
│   ├── lib/
│   │   ├── models/          # 数据模型 (Student, Classroom, Seat)
│   │   ├── providers/       # Provider 状态管理
│   │   ├── screens/         # 页面
│   │   │   ├── login_screen.dart
│   │   │   ├── classroom_screen.dart
│   │   │   ├── class_list_screen.dart
│   │   │   └── profile_screen.dart
│   │   ├── services/        # API / WebSocket / Storage 服务
│   │   ├── utils/           # 工具类 (颜色、时间格式化)
│   │   ├── widgets/         # 可复用组件 (SeatWidget, TopBadge)
│   │   └── config.dart      # 全局配置
│   └── pubspec.yaml
│
└── docs/
    └── plan.md              # 开发计划
```

---

## 🚀 快速开始

### 1. 启动后端服务

```bash
cd server

# 安装 Python 依赖
pip install -r requirements.txt

# 启动 FastAPI 服务（默认 8000 端口）
python main.py
```

- 服务地址：`http://localhost:8000`
- API 文档：`http://localhost:8000/docs`（Swagger UI）

### 2. 启动 H5 前端

```bash
cd h5

# 安装依赖
npm install

# 启动开发服务器
npm run dev
```

- 访问地址：`http://localhost:5173`

### 3. 运行 Flutter 应用

```bash
cd flutter_app

# 获取依赖
flutter pub get

# 运行（需连接设备或启动模拟器）
flutter run
```

> ⚠️ **注意**：真机调试需修改 `flutter_app/lib/config.dart` 中的 `apiBaseUrl` 和 `wsBaseUrl` 为后端实际 IP 地址。

---

## 📡 API 接口

### 学生相关

| 方法 | 路径 | 说明 |
|------|------|------|
| `POST` | `/api/student/register` | 学生注册（学号 + 姓名） |
| `POST` | `/api/student/login` | 学生登录 |
| `GET` | `/api/student/{id}` | 获取学生信息 |
| `PUT` | `/api/student/{id}` | 更新学生信息（含头像） |

### 教室相关

| 方法 | 路径 | 说明 |
|------|------|------|
| `POST` | `/api/classroom/join` | 加入教室（自动分配座位） |
| `POST` | `/api/classroom/leave` | 离开教室 |
| `GET` | `/api/classroom/active` | 获取当前活跃教室 |
| `GET` | `/api/classroom/list` | 所有班级列表 |
| `GET` | `/api/classroom/{id}` | 班级详情（含座位信息） |
| `GET` | `/api/classroom/student/{id}/stats` | 学生学习统计 |

### WebSocket 实时通信

```
ws://localhost:8000/ws/student/{student_id}/{classroom_id}
```

#### 消息格式

```json
// 客户端 → 服务端：心跳
{"type": "heartbeat"}

// 服务端 → 客户端：学生加入
{"type": "student_joined", "data": {"student_id": 1, "seat_number": 5, "name": "张三"}}

// 服务端 → 客户端：学生离开
{"type": "student_left", "data": {"student_id": 1}}

// 服务端 → 客户端：排名更新
{"type": "ranking_update", "data": {"top3": [{"student_id": 1, "name": "张三", "duration": 3600}]}}
```

---

## 🎨 页面说明

### 登录页
- 学号 + 姓名注册/登录，首次使用自动注册
- 支持记住登录状态（本地存储）

### 教室主页
- 5×7 座位网格，实时显示在线学生头像和姓名
- Top3 学生头像旁显示金银铜勋章（🥇🥈🥉）
- 底部「开始学习 / 下课」按钮，一键加入或离开
- 可查看所有班级列表

### 个人中心
- 头像上传（Base64 存储）
- 学习数据面板：今日时长、本月出勤、累计时长
- 个人信息编辑

---

## ⚙️ 配置说明

### 后端配置 (`server/app/core/config.py`)

| 配置项 | 默认值 | 说明 |
|--------|--------|------|
| `DATABASE_URL` | `sqlite:///./virtualclass.db` | 数据库路径 |
| `MAX_STUDENTS_PER_CLASS` | `35` | 每班最大学生数 |
| `WS_HEARTBEAT_INTERVAL` | `30` | WebSocket 心跳间隔（秒） |

### Flutter 配置 (`flutter_app/lib/config.dart`)

| 配置项 | 默认值 | 说明 |
|--------|--------|------|
| `apiBaseUrl` | `http://10.8.17.119:8001/api` | API 服务地址 |
| `wsBaseUrl` | `ws://10.8.17.119:8001/ws` | WebSocket 地址 |
| `maxStudentsPerClass` | `35` | 每班最大学生数 |
| `gridColumns` | `5` | 座位网格列数 |
| `gridRows` | `7` | 座位网格行数 |
| `heartbeatInterval` | `30` | 心跳间隔（秒） |

---

## 📝 开发说明

### 数据库
- 使用 SQLite，首次运行自动创建表结构
- 数据库文件位于 `server/virtualclass.db`
- 主要表：`students`（学生）、`classrooms`（教室）、`study_records`（学习记录）

### 实时通信机制
- 学生加入教室后建立 WebSocket 长连接
- 客户端每 30 秒发送心跳包保持连接
- 服务端通过广播通知所有在线学生座位和排名变化

### 项目特点
- **零配置启动**：SQLite 无需额外安装数据库服务
- **局域网友好**：适合同一 WiFi 下的小组学习场景
- **多端一致**：H5 和 Flutter 共享同一后端 API
- **实时同步**：WebSocket 保证座位状态秒级更新

---

## 📄 License

MIT License
