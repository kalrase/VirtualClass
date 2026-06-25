# VirtualClass 开发计划

## 项目概述
基于 Windows 10 的局域网虚拟教室系统，支持三端（H5、小程序、Flutter APP），核心功能是模拟真实教室上课体验。

---

## 技术栈

| 层级 | 技术选择 | 说明 |
|------|---------|------|
| 后端 | Python + FastAPI + WebSocket + SQLite | 轻量高效，实时通信 |
| H5端 | Vue 3 + Vite + Element Plus | 响应式 Web |
| Flutter端 | Flutter 3.x | 原生体验 |
| 小程序端 | uni-app (Vue 3) | 一套代码多端运行 |

---

## 开发阶段

### Phase 1: 后端核心 (优先)
- [x] 项目结构搭建
- [ ] 数据库设计 (学生、班级、学习记录)
- [ ] WebSocket 实时通信服务
- [ ] RESTful API 接口
- [ ] 学生上下线管理
- [ ] 班级自动创建（满35人自动分班）

### Phase 2: H5 端
- [ ] 登录页（学号+姓名）
- [ ] 主教室页面（5×7 网格布局）
- [ ] 实时在线状态显示
- [ ] 学习时长统计 & Top3 徽章
- [ ] 查看所有班级
- [ ] "我的"页面

### Phase 3: Flutter 端
- [ ] 与 H5 端功能对齐
- [ ] 原生推送通知
- [ ] 离线缓存

### Phase 4: 小程序端
- [ ] uni-app 实现
- [ ] 微信登录集成

---

## 数据库设计

### students 表
```sql
CREATE TABLE students (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id TEXT UNIQUE NOT NULL,  -- 学号
    name TEXT NOT NULL,
    avatar TEXT,  -- Base64 编码头像
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### classrooms 表
```sql
CREATE TABLE classrooms (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,  -- 班级名称，如 "一年级一班"
    status TEXT DEFAULT 'active',  -- active/ended
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP
);
```

### seats 表 (学生座位)
```sql
CREATE TABLE seats (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    classroom_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    seat_number INTEGER NOT NULL,  -- 1-35
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    left_at TIMESTAMP,
    FOREIGN KEY (classroom_id) REFERENCES classrooms(id),
    FOREIGN KEY (student_id) REFERENCES students(id)
);
```

### study_records 表
```sql
CREATE TABLE study_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    classroom_id INTEGER NOT NULL,
    date TEXT NOT NULL,  -- YYYY-MM-DD
    duration INTEGER DEFAULT 0,  -- 学习时长（秒）
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (classroom_id) REFERENCES classrooms(id)
);
```

---

## API 设计

### REST API
| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/student/register | 学生注册 |
| POST | /api/student/login | 学生登录 |
| GET | /api/student/{id} | 获取学生信息 |
| POST | /api/classroom/join | 加入教室 |
| POST | /api/classroom/leave | 离开教室 |
| GET | /api/classroom/current | 获取当前教室状态 |
| GET | /api/classrooms | 获取所有班级列表 |
| GET | /api/student/{id}/stats | 获取学生统计数据 |
| PUT | /api/student/{id}/avatar | 更新头像 |

### WebSocket 消息
```json
// 客户端 -> 服务器
{"type": "join", "data": {"student_id": "xxx", "name": "张三"}}
{"type": "heartbeat"}

// 服务器 -> 客户端
{"type": "student_joined", "data": {"student": {...}, "seat": 5}}
{"type": "student_left", "data": {"student_id": "xxx", "seat": 5}}
{"type": "classroom_update", "data": {"students": [...]}}
{"type": "ranking_update", "data": {"top3": [...]}}
```

---

## 页面设计要点

### 主教室页面
- 5×7 网格布局（35个座位）
- 每个座位显示：头像（圆形）+ 姓名
- 空座位显示占位图
- Top3 学生头像带金色边框/皇冠标识
- 右上角：当前班级名称、在线人数
- 底部按钮：「开始学习」「下课」

### "我的"页面
- 头像（可点击更换）
- 姓名、学号
- 今日学习时长（大字体显示）
- 本月出勤天数
- 累计学习时长
- 历史班级记录

### 视觉风格
- 卡通风格配色（明亮、活力）
- 圆角设计
- 动画过渡效果
- 年轻人喜欢的元素（emoji、渐变色）

---

## 启动方式

```bash
# 后端
cd server
pip install -r requirements.txt
python main.py

# H5端
cd h5
npm install
npm run dev

# Flutter端
cd flutter_app
flutter pub get
flutter run
```
