import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { classroomApi } from '@/api'

export const useClassroomStore = defineStore('classroom', () => {
  const classroom = ref(null)
  const students = ref([])
  const top3 = ref([])
  const isInClass = ref(false)
  const wsConnection = ref(null)

  const studentCount = computed(() => students.value.length)

  async function fetchActiveClassroom() {
    try {
      const res = await classroomApi.getActive()
      if (res.data) {
        classroom.value = res.data.classroom
        students.value = res.data.students
        top3.value = res.data.top3
      } else {
        classroom.value = null
        students.value = []
        top3.value = []
      }
    } catch (error) {
      console.error('获取教室状态失败', error)
    }
  }

  async function joinClassroom(studentId) {
    try {
      const res = await classroomApi.join(studentId)
      classroom.value = res.data.classroom
      isInClass.value = true
      await fetchActiveClassroom()
      return res.data
    } catch (error) {
      console.error('加入教室失败', error)
      throw error
    }
  }

  async function leaveClassroom(studentId) {
    try {
      await classroomApi.leave(studentId)
      isInClass.value = false
      await fetchActiveClassroom()
    } catch (error) {
      console.error('离开教室失败', error)
      throw error
    }
  }

  function connectWebSocket(studentId, classroomId) {
    const wsUrl = `ws://${window.location.hostname}:8000/ws/student/${studentId}/${classroomId}`
    const ws = new WebSocket(wsUrl)

    ws.onopen = () => {
      console.log('WebSocket 连接成功')
      // 启动心跳
      setInterval(() => {
        if (ws.readyState === WebSocket.OPEN) {
          ws.send(JSON.stringify({ type: 'heartbeat' }))
        }
      }, 30000)
    }

    ws.onmessage = (event) => {
      const message = JSON.parse(event.data)
      handleMessage(message)
    }

    ws.onclose = () => {
      console.log('WebSocket 连接关闭')
      // 尝试重连
      setTimeout(() => {
        if (isInClass.value) {
          connectWebSocket(studentId, classroomId)
        }
      }, 3000)
    }

    ws.onerror = (error) => {
      console.error('WebSocket 错误', error)
    }

    wsConnection.value = ws
  }

  function handleMessage(message) {
    switch (message.type) {
      case 'student_joined':
        fetchActiveClassroom()
        break
      case 'student_left':
        fetchActiveClassroom()
        break
      case 'classroom_update':
        students.value = message.data.students
        break
      case 'ranking_update':
        top3.value = message.data.top3
        break
      case 'heartbeat_ack':
        break
    }
  }

  function disconnectWebSocket() {
    if (wsConnection.value) {
      wsConnection.value.close()
      wsConnection.value = null
    }
  }

  return {
    classroom,
    students,
    top3,
    isInClass,
    studentCount,
    fetchActiveClassroom,
    joinClassroom,
    leaveClassroom,
    connectWebSocket,
    disconnectWebSocket
  }
})
