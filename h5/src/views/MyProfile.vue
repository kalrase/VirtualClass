<template>
  <div class="profile-container">
    <!-- 顶部导航 -->
    <div class="header">
      <el-button type="primary" text @click="router.back()">
        <el-icon><ArrowLeft /></el-icon>
        返回
      </el-button>
      <h2>我的</h2>
      <div></div>
    </div>

    <!-- 个人信息卡片 -->
    <div class="profile-card">
      <div class="avatar-section">
        <div class="avatar-wrapper" @click="handleAvatarClick">
          <img
            v-if="studentInfo?.avatar"
            :src="'data:image/png;base64,' + studentInfo.avatar"
            class="avatar"
          />
          <div v-else class="avatar-placeholder">
            {{ studentInfo?.name?.charAt(0) || '?' }}
          </div>
          <div class="avatar-overlay">
            <el-icon><Camera /></el-icon>
          </div>
        </div>
        <input
          ref="avatarInput"
          type="file"
          accept="image/*"
          style="display: none"
          @change="handleAvatarChange"
        />
      </div>

      <div class="info-section">
        <h3>{{ studentInfo?.name || '未登录' }}</h3>
        <p class="student-id">学号：{{ studentInfo?.student_id || '-' }}</p>
      </div>
    </div>

    <!-- 统计数据 -->
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon">⏱️</div>
        <div class="stat-value">{{ formatDuration(stats.today_duration) }}</div>
        <div class="stat-label">今日学习</div>
      </div>

      <div class="stat-card">
        <div class="stat-icon">📅</div>
        <div class="stat-value">{{ stats.month_days || 0 }}<span class="unit">天</span></div>
        <div class="stat-label">本月出勤</div>
      </div>

      <div class="stat-card">
        <div class="stat-icon">📚</div>
        <div class="stat-value">{{ formatDuration(stats.total_duration) }}</div>
        <div class="stat-label">累计学习</div>
      </div>
    </div>

    <!-- 功能列表 -->
    <div class="menu-list">
      <div class="menu-item" @click="router.push('/classrooms')">
        <div class="menu-icon">📋</div>
        <div class="menu-text">历史班级</div>
        <el-icon><ArrowRight /></el-icon>
      </div>

      <div class="menu-item" @click="handleLogout">
        <div class="menu-icon">🚪</div>
        <div class="menu-text">退出登录</div>
        <el-icon><ArrowRight /></el-icon>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { classroomApi, studentApi } from '@/api'
import { ElMessage, ElMessageBox } from 'element-plus'

const router = useRouter()
const authStore = useAuthStore()
const avatarInput = ref(null)

const studentInfo = computed(() => authStore.studentInfo)
const stats = ref({
  today_duration: 0,
  month_days: 0,
  total_duration: 0
})

function formatDuration(seconds) {
  if (!seconds) return '0分钟'
  const hours = Math.floor(seconds / 3600)
  const minutes = Math.floor((seconds % 3600) / 60)
  if (hours > 0) {
    return `${hours}小时${minutes}分钟`
  }
  return `${minutes}分钟`
}

async function fetchStats() {
  try {
    const studentId = authStore.studentId
    if (!studentId) return
    const res = await classroomApi.getStudentStats(studentId)
    stats.value = res.data
  } catch (error) {
    console.error('获取统计数据失败', error)
  }
}

function handleAvatarClick() {
  avatarInput.value?.click()
}

async function handleAvatarChange(event) {
  const file = event.target.files[0]
  if (!file) return

  // 检查文件大小 (限制 2MB)
  if (file.size > 2 * 1024 * 1024) {
    ElMessage.warning('图片大小不能超过 2MB')
    return
  }

  try {
    // 转换为 Base64
    const base64 = await fileToBase64(file)
    const studentId = authStore.studentId

    await studentApi.updateStudent(studentId, { avatar: base64 })
    await authStore.fetchStudentInfo()
    ElMessage.success('头像更新成功')
  } catch (error) {
    ElMessage.error('头像更新失败')
  }
}

function fileToBase64(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader()
    reader.readAsDataURL(file)
    reader.onload = () => {
      // 移除 data:image/xxx;base64, 前缀
      const base64 = reader.result.split(',')[1]
      resolve(base64)
    }
    reader.onerror = reject
  })
}

async function handleLogout() {
  try {
    await ElMessageBox.confirm('确定要退出登录吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    authStore.logout()
    router.push('/login')
    ElMessage.success('已退出登录')
  } catch {
    // 取消操作
  }
}

onMounted(() => {
  authStore.fetchStudentInfo()
  fetchStats()
})
</script>

<style lang="scss" scoped>
.profile-container {
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px;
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

  h2 {
    color: #fff;
    margin: 0;
    font-size: 20px;
  }
}

.profile-card {
  background: rgba(255, 255, 255, 0.95);
  border-radius: 20px;
  padding: 30px;
  text-align: center;
  margin-bottom: 20px;
  max-width: 500px;
  margin-left: auto;
  margin-right: auto;

  .avatar-section {
    margin-bottom: 16px;

    .avatar-wrapper {
      width: 100px;
      height: 100px;
      border-radius: 50%;
      margin: 0 auto;
      position: relative;
      cursor: pointer;
      overflow: hidden;

      .avatar {
        width: 100%;
        height: 100%;
        object-fit: cover;
      }

      .avatar-placeholder {
        width: 100%;
        height: 100%;
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        display: flex;
        align-items: center;
        justify-content: center;
        color: #fff;
        font-size: 40px;
        font-weight: 600;
      }

      .avatar-overlay {
        position: absolute;
        bottom: 0;
        left: 0;
        right: 0;
        height: 30px;
        background: rgba(0, 0, 0, 0.5);
        display: flex;
        align-items: center;
        justify-content: center;
        color: #fff;
        font-size: 14px;
        opacity: 0;
        transition: opacity 0.3s;
      }

      &:hover .avatar-overlay {
        opacity: 1;
      }
    }
  }

  .info-section {
    h3 {
      margin: 0 0 8px;
      font-size: 22px;
      color: #333;
    }

    .student-id {
      color: #666;
      margin: 0;
      font-size: 14px;
    }
  }
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  margin-bottom: 20px;
  max-width: 500px;
  margin-left: auto;
  margin-right: auto;
}

.stat-card {
  background: rgba(255, 255, 255, 0.95);
  border-radius: 16px;
  padding: 20px 12px;
  text-align: center;

  .stat-icon {
    font-size: 32px;
    margin-bottom: 8px;
  }

  .stat-value {
    font-size: 20px;
    font-weight: 700;
    color: #333;
    margin-bottom: 4px;

    .unit {
      font-size: 12px;
      font-weight: 400;
      color: #666;
    }
  }

  .stat-label {
    font-size: 12px;
    color: #666;
  }
}

.menu-list {
  max-width: 500px;
  margin: 0 auto;
  background: rgba(255, 255, 255, 0.95);
  border-radius: 16px;
  overflow: hidden;
}

.menu-item {
  display: flex;
  align-items: center;
  padding: 16px 20px;
  cursor: pointer;
  transition: background 0.2s;
  border-bottom: 1px solid #f0f0f0;

  &:last-child {
    border-bottom: none;
  }

  &:hover {
    background: #f5f5f5;
  }

  .menu-icon {
    font-size: 24px;
    margin-right: 12px;
  }

  .menu-text {
    flex: 1;
    font-size: 16px;
    color: #333;
  }

  .el-icon {
    color: #999;
  }
}
</style>
