import { defineStore } from 'pinia'
import { ref } from 'vue'
import { studentApi } from '@/api'

export const useAuthStore = defineStore('auth', () => {
  const studentId = ref(localStorage.getItem('student_id') || '')
  const studentInfo = ref(null)

  async function login(studentNo, name) {
    try {
      // 先尝试登录
      const res = await studentApi.login({ student_id: studentNo })
      studentId.value = res.data.id
      studentInfo.value = res.data
      localStorage.setItem('student_id', res.data.id)
      return res.data
    } catch (error) {
      // 登录失败则注册
      if (error.response?.status === 404) {
        const regRes = await studentApi.register({ student_id: studentNo, name })
        studentId.value = regRes.data.id
        studentInfo.value = regRes.data
        localStorage.setItem('student_id', regRes.data.id)
        return regRes.data
      }
      throw error
    }
  }

  async function fetchStudentInfo() {
    if (!studentId.value) return
    try {
      const res = await studentApi.getStudent(studentId.value)
      studentInfo.value = res.data
    } catch (error) {
      console.error('获取学生信息失败', error)
    }
  }

  function logout() {
    studentId.value = ''
    studentInfo.value = null
    localStorage.removeItem('student_id')
  }

  return {
    studentId,
    studentInfo,
    login,
    fetchStudentInfo,
    logout
  }
})
