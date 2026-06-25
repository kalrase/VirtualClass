from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from pydantic import BaseModel
from typing import Optional
from app.core.database import get_db
from app.models.student import Student

router = APIRouter(prefix="/student", tags=["学生"])


class StudentRegister(BaseModel):
    student_id: str
    name: str


class StudentLogin(BaseModel):
    student_id: str


class StudentUpdate(BaseModel):
    name: Optional[str] = None
    avatar: Optional[str] = None


@router.post("/register")
async def register(data: StudentRegister, db: AsyncSession = Depends(get_db)):
    """学生注册"""
    result = await db.execute(select(Student).where(Student.student_id == data.student_id))
    existing = result.scalars().first()
    if existing:
        raise HTTPException(status_code=400, detail="学号已存在")

    student = Student(student_id=data.student_id, name=data.name)
    db.add(student)
    await db.commit()
    await db.refresh(student)

    return {"code": 200, "message": "注册成功", "data": student.to_dict()}


@router.post("/login")
async def login(data: StudentLogin, db: AsyncSession = Depends(get_db)):
    """学生登录"""
    result = await db.execute(select(Student).where(Student.student_id == data.student_id))
    student = result.scalars().first()
    if not student:
        raise HTTPException(status_code=404, detail="学生不存在")

    return {"code": 200, "message": "登录成功", "data": student.to_dict()}


@router.get("/{student_id}")
async def get_student(student_id: int, db: AsyncSession = Depends(get_db)):
    """获取学生信息"""
    result = await db.execute(select(Student).where(Student.id == student_id))
    student = result.scalars().first()
    if not student:
        raise HTTPException(status_code=404, detail="学生不存在")

    return {"code": 200, "data": student.to_dict()}


@router.put("/{student_id}")
async def update_student(student_id: int, data: StudentUpdate, db: AsyncSession = Depends(get_db)):
    """更新学生信息"""
    result = await db.execute(select(Student).where(Student.id == student_id))
    student = result.scalars().first()
    if not student:
        raise HTTPException(status_code=404, detail="学生不存在")

    if data.name is not None:
        student.name = data.name
    if data.avatar is not None:
        student.avatar = data.avatar

    await db.commit()
    await db.refresh(student)

    return {"code": 200, "message": "更新成功", "data": student.to_dict()}
