from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    PROJECT_NAME: str = "VirtualClass"
    API_V1_STR: str = "/api"

    # 数据库配置
    DATABASE_URL: str = "sqlite+aiosqlite:///./virtualclass.db"

    # JWT 配置
    SECRET_KEY: str = "virtualclass-secret-key-change-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7天

    # WebSocket 配置
    WS_HEARTBEAT_INTERVAL: int = 30  # 心跳间隔（秒）

    # 班级配置
    MAX_STUDENTS_PER_CLASS: int = 35  # 每班最大学生数

    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()
