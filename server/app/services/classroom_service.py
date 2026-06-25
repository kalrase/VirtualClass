from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, update
from datetime import datetime, date
from typing import Optional, List
from app.models.classroom import Classroom, Seat
from app.models.student import Student
from app.models.study_record import StudyRecord
from app.core.config import settings


class ClassroomService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_active_classroom(self) -> Optional[Classroom]:
        """获取当前活跃的班级"""
        result = await self.db.execute(
            select(Classroom).where(Classroom.status == "active").order_by(Classroom.id.desc())
        )
        return result.scalars().first()

    async def create_classroom(self, name: str) -> Classroom:
        """创建新班级"""
        classroom = Classroom(name=name, status="active")
        self.db.add(classroom)
        await self.db.commit()
        await self.db.refresh(classroom)
        return classroom

    async def get_or_create_classroom(self) -> Classroom:
        """获取当前班级，如果没有则创建"""
        classroom = await self.get_active_classroom()
        if not classroom:
            count = await self._count_classrooms()
            classroom = await self.create_classroom(f"虚拟班级 {count + 1}")
        return classroom

    async def _count_classrooms(self) -> int:
        result = await self.db.execute(select(Classroom))
        return len(result.scalars().all())

    async def get_classroom_students(self, classroom_id: int) -> List[dict]:
        """获取班级内所有在线学生"""
        result = await self.db.execute(
            select(Seat, Student)
            .join(Student, Seat.student_id == Student.id)
            .where(Seat.classroom_id == classroom_id, Seat.left_at.is_(None))
            .order_by(Seat.seat_number)
        )
        rows = result.all()
        students = []
        for seat, student in rows:
            student_dict = student.to_dict()
            student_dict["seat_number"] = seat.seat_number
            student_dict["joined_at"] = seat.joined_at.isoformat() if seat.joined_at else None
            students.append(student_dict)
        return students

    async def get_available_seat_number(self, classroom_id: int) -> Optional[int]:
        """获取可用的座位号"""
        result = await self.db.execute(
            select(Seat.seat_number)
            .where(Seat.classroom_id == classroom_id, Seat.left_at.is_(None))
        )
        occupied = {row[0] for row in result.all()}
        for i in range(1, settings.MAX_STUDENTS_PER_CLASS + 1):
            if i not in occupied:
                return i
        return None

    async def join_classroom(self, student_id: int) -> dict:
        """学生加入教室"""
        classroom = await self.get_or_create_classroom()

        # 检查学生是否已在教室中
        existing = await self.db.execute(
            select(Seat).where(
                Seat.student_id == student_id,
                Seat.classroom_id == classroom.id,
                Seat.left_at.is_(None)
            )
        )
        existing_seat = existing.scalars().first()
        if existing_seat:
            return {
                "classroom": classroom.to_dict(),
                "seat_number": existing_seat.seat_number,
                "is_new": False
            }

        # 获取可用座位号
        seat_number = await self.get_available_seat_number(classroom.id)

        # 如果没有空位，创建新班级
        if seat_number is None:
            count = await self._count_classrooms()
            classroom = await self.create_classroom(f"虚拟班级 {count + 1}")
            seat_number = 1

        # 分配座位
        seat = Seat(
            classroom_id=classroom.id,
            student_id=student_id,
            seat_number=seat_number
        )
        self.db.add(seat)

        # 创建或更新今日学习记录
        today = date.today().isoformat()
        result = await self.db.execute(
            select(StudyRecord).where(
                StudyRecord.student_id == student_id,
                StudyRecord.classroom_id == classroom.id,
                StudyRecord.date == today
            )
        )
        record = result.scalars().first()
        if not record:
            record = StudyRecord(
                student_id=student_id,
                classroom_id=classroom.id,
                date=today,
                duration=0
            )
            self.db.add(record)

        await self.db.commit()
        await self.db.refresh(seat)

        return {
            "classroom": classroom.to_dict(),
            "seat_number": seat_number,
            "is_new": True
        }

    async def leave_classroom(self, student_id: int) -> dict:
        """学生离开教室"""
        # 查找学生当前座位
        result = await self.db.execute(
            select(Seat).where(
                Seat.student_id == student_id,
                Seat.left_at.is_(None)
            )
        )
        seat = result.scalars().first()
        if not seat:
            return {"error": "学生不在任何教室中"}

        # 更新离开时间
        seat.left_at = datetime.now()

        # 更新学习时长
        if seat.joined_at:
            duration = int((datetime.now() - seat.joined_at).total_seconds())
            today = date.today().isoformat()
            result = await self.db.execute(
                select(StudyRecord).where(
                    StudyRecord.student_id == student_id,
                    StudyRecord.classroom_id == seat.classroom_id,
                    StudyRecord.date == today
                )
            )
            record = result.scalars().first()
            if record:
                record.duration += duration

        await self.db.commit()

        return {
            "classroom_id": seat.classroom_id,
            "seat_number": seat.seat_number
        }

    async def get_all_classrooms(self) -> List[dict]:
        """获取所有班级列表"""
        result = await self.db.execute(
            select(Classroom).order_by(Classroom.created_at.desc())
        )
        classrooms = result.scalars().all()
        classroom_list = []
        for classroom in classrooms:
            # 获取每个班级的学生数
            students = await self.get_classroom_students(classroom.id)
            classroom_dict = classroom.to_dict()
            classroom_dict["student_count"] = len(students)
            classroom_list.append(classroom_dict)
        return classroom_list

    async def get_student_stats(self, student_id: int) -> dict:
        """获取学生统计数据"""
        # 今日学习时长
        today = date.today().isoformat()
        result = await self.db.execute(
            select(StudyRecord).where(
                StudyRecord.student_id == student_id,
                StudyRecord.date == today
            )
        )
        today_records = result.scalars().all()
        today_duration = sum(r.duration for r in today_records)

        # 本月出勤天数
        month_start = date.today().replace(day=1).isoformat()
        result = await self.db.execute(
            select(StudyRecord.date).where(
                StudyRecord.student_id == student_id,
                StudyRecord.date >= month_start
            ).distinct()
        )
        month_days = len(result.all())

        # 累计学习时长
        result = await self.db.execute(
            select(StudyRecord).where(StudyRecord.student_id == student_id)
        )
        all_records = result.scalars().all()
        total_duration = sum(r.duration for r in all_records)

        return {
            "today_duration": today_duration,
            "month_days": month_days,
            "total_duration": total_duration
        }

    async def get_classroom_top3(self, classroom_id: int) -> List[dict]:
        """获取班级今日学习时长 Top3"""
        today = date.today().isoformat()
        result = await self.db.execute(
            select(StudyRecord, Student)
            .join(Student, StudyRecord.student_id == Student.id)
            .where(
                StudyRecord.classroom_id == classroom_id,
                StudyRecord.date == today
            )
            .order_by(StudyRecord.duration.desc())
            .limit(3)
        )
        rows = result.all()
        top3 = []
        for record, student in rows:
            top3.append({
                "student_id": student.id,
                "name": student.name,
                "avatar": student.avatar,
                "duration": record.duration
            })
        return top3
