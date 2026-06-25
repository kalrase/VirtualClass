import json
import asyncio
from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from typing import Dict, Set
from datetime import datetime

router = APIRouter(tags=["WebSocket"])


class ConnectionManager:
    """WebSocket 连接管理器"""

    def __init__(self):
        # classroom_id -> set of (websocket, student_id)
        self.active_connections: Dict[int, Set[tuple]] = {}
        self.student_connections: Dict[int, tuple] = {}  # student_id -> (ws, classroom_id)

    async def connect(self, websocket: WebSocket, student_id: int, classroom_id: int):
        await websocket.accept()

        if classroom_id not in self.active_connections:
            self.active_connections[classroom_id] = set()

        self.active_connections[classroom_id].add((websocket, student_id))
        self.student_connections[student_id] = (websocket, classroom_id)

    def disconnect(self, websocket: WebSocket, student_id: int, classroom_id: int):
        if classroom_id in self.active_connections:
            self.active_connections[classroom_id].discard((websocket, student_id))
            if not self.active_connections[classroom_id]:
                del self.active_connections[classroom_id]

        if student_id in self.student_connections:
            del self.student_connections[student_id]

    async def broadcast_to_classroom(self, classroom_id: int, message: dict, exclude_student_id: int = None):
        """向教室所有学生广播消息"""
        if classroom_id not in self.active_connections:
            return

        message_str = json.dumps(message, ensure_ascii=False)
        disconnected = []

        for ws, sid in self.active_connections[classroom_id]:
            if sid == exclude_student_id:
                continue
            try:
                await ws.send_text(message_str)
            except Exception:
                disconnected.append((ws, sid))

        # 清理断开的连接
        for ws, sid in disconnected:
            self.disconnect(ws, sid, classroom_id)

    async def send_to_student(self, student_id: int, message: dict):
        """向单个学生发送消息"""
        if student_id not in self.student_connections:
            return

        ws, _ = self.student_connections[student_id]
        try:
            await ws.send_text(json.dumps(message, ensure_ascii=False))
        except Exception:
            pass

    def get_online_students(self, classroom_id: int) -> list:
        """获取教室在线学生ID列表"""
        if classroom_id not in self.active_connections:
            return []
        return [sid for _, sid in self.active_connections[classroom_id]]


manager = ConnectionManager()


@router.websocket("/ws/student/{student_id}/{classroom_id}")
async def websocket_endpoint(websocket: WebSocket, student_id: int, classroom_id: int):
    """学生 WebSocket 连接"""
    await manager.connect(websocket, student_id, classroom_id)

    try:
        # 通知其他学生有新人加入
        await manager.broadcast_to_classroom(
            classroom_id,
            {
                "type": "student_joined",
                "data": {"student_id": student_id}
            },
            exclude_student_id=student_id
        )

        while True:
            data = await websocket.receive_text()
            message = json.loads(data)

            if message.get("type") == "heartbeat":
                await websocket.send_text(json.dumps({"type": "heartbeat_ack"}))

            elif message.get("type") == "chat":
                # 聊天消息广播
                await manager.broadcast_to_classroom(
                    classroom_id,
                    {
                        "type": "chat_message",
                        "data": {
                            "student_id": student_id,
                            "message": message.get("message", ""),
                            "timestamp": datetime.now().isoformat()
                        }
                    }
                )

    except WebSocketDisconnect:
        manager.disconnect(websocket, student_id, classroom_id)
        # 通知其他学生有人离开
        await manager.broadcast_to_classroom(
            classroom_id,
            {
                "type": "student_left",
                "data": {"student_id": student_id}
            }
        )
    except Exception as e:
        manager.disconnect(websocket, student_id, classroom_id)
        await manager.broadcast_to_classroom(
            classroom_id,
            {
                "type": "student_left",
                "data": {"student_id": student_id}
            }
        )
