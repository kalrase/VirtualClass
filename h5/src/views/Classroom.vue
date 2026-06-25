<template>
  <div class="classroom-container">
    <!-- 顶部栏 -->
    <div class="header">
      <div class="header-left">
        <el-button type="primary" text @click="router.push('/classrooms')">
          <el-icon><List /></el-icon>
          所有班级
        </el-button>
      </div>
      <div class="header-center">
        <h2>{{ classroom?.name || '虚拟教室' }}</h2>
        <span class="student-count">
          <el-icon><User /></el-icon>
          {{ studentCount }}/35
        </span>
      </div>
      <div class="header-right">
        <el-button type="primary" text @click="router.push('/my')">
          <el-icon><UserFilled /></el-icon>
          我的
        </el-button>
      </div>
    </div>

    <!-- Top3 展示 -->
    <div class="top3-section" v-if="top3.length > 0">
      <div class="top3-item" v-for="(item, index) in top3" :key="item.student_id">
        <div class="rank-badge" :class="'rank-' + (index + 1)">
          {{ index === 0 ? '🥇' : index === 1 ? '🥈' : '🥉' }}
        </div>
        <div class="avatar-wrapper">
          <img
            v-if="item.avatar"
            :src="'data:image/png;base64,' + item.avatar"
            class="avatar"
          />
          <div v-else class="avatar-placeholder">
            {{ item.name?.charAt(0) }}
          </div>
        </div>
        <div class="student-name">{{ item.name }}</div>
        <div class="study-time">{{ formatDuration(item.duration) }}</div>
      </div>
    </div>

    <!-- 座位网格 5x7 -->
    <div class="seats-grid">
      <div
        v-for="seat in 35"
        :key="seat"
        class="seat-item"
        :class="{ 'seat-occupied': getSeatStudent(seat), 'seat-top3': getTop3Rank(seat) > 0 }"
      >
        <template v-if="getSeatStudent(seat)">
          <div class="seat-avatar-wrapper">
            <img
              v-if="getSeatStudent(seat).avatar"
              :src="'data:image/png;base64,' + getSeatStudent(seat).avatar"
              class="seat-avatar"
            />
            <div v-else class="seat-avatar-placeholder">
              {{ getSeatStudent(seat).name?.charAt(0) }}
            </div>
            <div v-if="getTop3Rank(seat)" class="medal">{{ getTop3Rank(seat) === 1 ? '🥇' : getTop3Rank(seat) === 2 ? '🥈' : '🥉' }}</div>
          </div>
          <div class="seat-name">{{ getSeatStudent(seat).name }}</div>
          <div class="seat-status online">在线</div>
        </template>
        <template v-else>
          <div class="seat-empty">
            <div class="seat-number">{{ seat }}</div>
            <div class="seat-status">空座</div>
          </div>
        </template>
      </div>
    </div>

    <!-- 底部操作栏 -->
    <div class="footer">
      <el-button
        v-if="!isInClass"
        type="primary"
        size="large"
        class="action-btn join-btn"
        :loading="actionLoading"
        @click="handleJoin"
      >
        <el-icon><VideoPlay /></el-icon>
        开始学习
      </el-button>
      <el-button
        v-else
        type="danger"
        size="large"
        class="action-btn leave-btn"
        :loading="actionLoading"
        @click="handleLeave"
      >
        <el-icon><VideoPause /></el-icon>
        下课
      </el-button>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useClassroomStore } from '@/stores/classroom'
import { ElMessage } from 'element-plus'

const router = useRouter()
const authStore = useAuthStore()
const classroomStore = useClassroomStore()

const actionLoading = ref(false)

const classroom = computed(() => classroomStore.classroom)
const students = computed(() => classroomStore.students)
const top3 = computed(() => classroomStore.top3)
const isInClass = computed(() => classroomStore.isInClass)
const studentCount = computed(() => classroomStore.studentCount)

function getSeatStudent(seatNumber) {
  return students.value.find(s => s.seat_number === seatNumber)
}

function getTop3Rank(seatNumber) {
  const student = getSeatStudent(seatNumber)
  if (!student) return 0
  const idx = top3.value.findIndex(t => t.student_id === student.id)
  return idx >= 0 ? idx + 1 : 0
}

function formatDuration(seconds) {
  if (!seconds) return '0分钟'
  const hours = Math.floor(seconds / 3600)
  const minutes = Math.floor((seconds % 3600) / 60)
  if (hours > 0) {
    return `${hours}小时${minutes}分钟`
  }
  return `${minutes}分钟`
}

async function handleJoin() {
  try {
    actionLoading.value = true
    const studentId = parseInt(authStore.studentId)
    const result = await classroomStore.joinClassroom(studentId)
    ElMessage.success('成功加入教室！')
    classroomStore.connectWebSocket(studentId, result.classroom.id)
  } catch (error) {
    ElMessage.error('加入教室失败')
  } finally {
    actionLoading.value = false
  }
}

async function handleLeave() {
  try {
    actionLoading.value = true
    const studentId = parseInt(authStore.studentId)
    await classroomStore.leaveClassroom(studentId)
    classroomStore.disconnectWebSocket()
    ElMessage.success('已离开教室')
  } catch (error) {
    ElMessage.error('离开教室失败')
  } finally {
    actionLoading.value = false
  }
}

onMounted(() => {
  classroomStore.fetchActiveClassroom()
})

onUnmounted(() => {
  classroomStore.disconnectWebSocket()
})
</script>

<style lang="scss" scoped>
.classroom-container {
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px;
  padding-bottom: 100px;
}

.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(10px);
  border-radius: 16px;
  margin-bottom: 20px;

  .header-center {
    text-align: center;

    h2 {
      color: #fff;
      margin: 0;
      font-size: 20px;
    }

    .student-count {
      color: rgba(255, 255, 255, 0.9);
      font-size: 14px;
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 4px;
      margin-top: 4px;
    }
  }
}

.top3-section {
  display: flex;
  justify-content: center;
  gap: 30px;
  margin-bottom: 24px;
  padding: 20px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 16px;

  .top3-item {
    text-align: center;
    position: relative;

    .rank-badge {
      font-size: 28px;
      margin-bottom: 8px;
    }

    .avatar-wrapper {
      width: 60px;
      height: 60px;
      border-radius: 50%;
      overflow: hidden;
      margin: 0 auto 8px;
      border: 3px solid #ffd700;
      box-shadow: 0 4px 12px rgba(255, 215, 0, 0.4);

      .avatar {
        width: 100%;
        height: 100%;
        object-fit: cover;
      }

      .avatar-placeholder {
        width: 100%;
        height: 100%;
        background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        display: flex;
        align-items: center;
        justify-content: center;
        color: #fff;
        font-size: 24px;
        font-weight: 600;
      }
    }

    .student-name {
      color: #fff;
      font-size: 14px;
      font-weight: 600;
    }

    .study-time {
      color: rgba(255, 255, 255, 0.8);
      font-size: 12px;
      margin-top: 4px;
    }
  }
}

.seats-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 12px;
  max-width: 800px;
  margin: 0 auto;
}

.seat-item {
  background: rgba(255, 255, 255, 0.15);
  border-radius: 16px;
  padding: 12px 8px;
  text-align: center;
  transition: all 0.3s ease;
  min-height: 100px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;

  &.seat-occupied {
    background: rgba(255, 255, 255, 0.25);
    transform: scale(1.02);
  }

  &.seat-top3 {
    background: rgba(255, 215, 0, 0.2);
    border: 2px solid rgba(255, 215, 0, 0.5);
  }

  .seat-avatar-wrapper {
    position: relative;
    width: 48px;
    height: 48px;
    margin-bottom: 6px;

    .seat-avatar {
      width: 100%;
      height: 100%;
      border-radius: 50%;
      object-fit: cover;
      border: 2px solid rgba(255, 255, 255, 0.8);
    }

    .seat-avatar-placeholder {
      width: 100%;
      height: 100%;
      border-radius: 50%;
      background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
      display: flex;
      align-items: center;
      justify-content: center;
      color: #fff;
      font-size: 18px;
      font-weight: 600;
    }

    .medal {
      position: absolute;
      top: -8px;
      right: -6px;
      font-size: 12px;
    }
  }

  .seat-name {
    color: #fff;
    font-size: 12px;
    font-weight: 600;
    margin-bottom: 2px;
    max-width: 100%;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .seat-status {
    font-size: 10px;
    color: rgba(255, 255, 255, 0.6);

    &.online {
      color: #4ade80;
    }
  }

  .seat-empty {
    .seat-number {
      color: rgba(255, 255, 255, 0.3);
      font-size: 20px;
      font-weight: 600;
    }
  }
}

.footer {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  padding: 16px 20px;
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(10px);
  display: flex;
  justify-content: center;
}

.action-btn {
  width: 200px;
  height: 56px;
  border-radius: 28px;
  font-size: 18px;
  font-weight: 600;
  border: none;

  &.join-btn {
    background: linear-gradient(135deg, #4ade80 0%, #22c55e 100%);
    box-shadow: 0 8px 20px rgba(74, 222, 128, 0.4);

    &:hover {
      transform: translateY(-2px);
    }
  }

  &.leave-btn {
    background: linear-gradient(135deg, #f87171 0%, #ef4444 100%);
    box-shadow: 0 8px 20px rgba(248, 113, 113, 0.4);

    &:hover {
      transform: translateY(-2px);
    }
  }
}
</style>
