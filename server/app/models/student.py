from sqlalchemy import Column, Integer, String, DateTime, Text
from sqlalchemy.sql import func
from app.core.database import Base


class Student(Base):
    __tablename__ = "students"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    student_id = Column(String(50), unique=True, index=True, nullable=False, comment="学号")
    name = Column(String(100), nullable=False, comment="姓名")
    avatar = Column(Text, nullable=True, comment="Base64编码头像")
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    def to_dict(self):
        return {
            "id": self.id,
            "student_id": self.student_id,
            "name": self.name,
            "avatar": self.avatar,
            "created_at": self.created_at.isoformat() if self.created_at else None
        }
