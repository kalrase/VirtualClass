import http from './http'

// 学生相关 API
export const studentApi = {
  // 注册
  register(data) {
    return http.post('/student/register', data)
  },

  // 登录
  login(data) {
    return http.post('/student/login', data)
  },

  // 获取学生信息
  getStudent(studentId) {
    return http.get(`/student/${studentId}`)
  },

  // 更新学生信息
  updateStudent(studentId, data) {
    return http.put(`/student/${studentId}`, data)
  }
}

// 教室相关 API
export const classroomApi = {
  // 加入教室
  join(studentId) {
    return http.post('/classroom/join', { student_id: studentId })
  },

  // 离开教室
  leave(studentId) {
    return http.post('/classroom/leave', { student_id: studentId })
  },

  // 获取当前活跃教室
  getActive() {
    return http.get('/classroom/active')
  },

  // 获取所有班级列表
  getList() {
    return http.get('/classroom/list')
  },

  // 获取班级详情
  getDetail(classroomId) {
    return http.get(`/classroom/${classroomId}`)
  },

  // 获取学生统计
  getStudentStats(studentId) {
    return http.get(`/classroom/student/${studentId}/stats`)
  }
}
