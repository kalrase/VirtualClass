from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel
from app.core.database import get_db
from app.services.classroom_service import ClassroomService

router = APIRouter(prefix="/classroom", tags=["教室"])


class JoinRequest(BaseModel):
    student_id: int


class LeaveRequest(BaseModel):
    student_id: int


@router.post("/join")
async def join_classroom(data: JoinRequest, db: AsyncSession = Depends(get_db)):
    """学生加入教室"""
    service = ClassroomService(db)
    result = await service.join_classroom(data.student_id)
    if "error" in result:
        raise HTTPException(status_code=400, detail=result["error"])
    return {"code": 200, "message": "加入教室成功", "data": result}


@router.post("/leave")
async def leave_classroom(data: LeaveRequest, db: AsyncSession = Depends(get_db)):
    """学生离开教室"""
    service = ClassroomService(db)
    result = await service.leave_classroom(data.student_id)
    if "error" in result:
        raise HTTPException(status_code=400, detail=result["error"])
    return {"code": 200, "message": "离开教室成功", "data": result}


@router.get("/active")
async def get_active_classroom(db: AsyncSession = Depends(get_db)):
    """获取当前活跃教室状态"""
    service = ClassroomService(db)
    classroom = await service.get_active_classroom()
    if not classroom:
        return {"code": 200, "data": None}

    students = await service.get_classroom_students(classroom.id)
    top3 = await service.get_classroom_top3(classroom.id)

    return {
        "code": 200,
        "data": {
            "classroom": classroom.to_dict(),
            "students": students,
            "top3": top3,
            "student_count": len(students)
        }
    }


@router.get("/list")
async def get_classroom_list(db: AsyncSession = Depends(get_db)):
    """获取所有班级列表"""
    service = ClassroomService(db)
    classrooms = await service.get_all_classrooms()
    return {"code": 200, "data": classrooms}


@router.get("/{classroom_id}")
async def get_classroom_detail(classroom_id: int, db: AsyncSession = Depends(get_db)):
    """获取班级详情"""
    service = ClassroomService(db)
    students = await service.get_classroom_students(classroom_id)
    top3 = await service.get_classroom_top3(classroom_id)

    return {
        "code": 200,
        "data": {
            "students": students,
            "top3": top3,
            "student_count": len(students)
        }
    }


@router.get("/student/{student_id}/stats")
async def get_student_stats(student_id: int, db: AsyncSession = Depends(get_db)):
    """获取学生统计数据"""
    service = ClassroomService(db)
    stats = await service.get_student_stats(student_id)
    return {"code": 200, "data": stats}
