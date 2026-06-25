<template>
  <div class="classlist-container">
    <!-- 顶部导航 -->
    <div class="header">
      <el-button type="primary" text @click="router.back()">
        <el-icon><ArrowLeft /></el-icon>
        返回
      </el-button>
      <h2>所有班级</h2>
      <div></div>
    </div>

    <!-- 班级列表 -->
    <div class="classroom-list">
      <div
        v-for="classroom in classrooms"
        :key="classroom.id"
        class="classroom-card"
        :class="{ active: classroom.status === 'active' }"
        @click="viewClassroom(classroom)"
      >
        <div class="card-header">
          <div class="classroom-name">{{ classroom.name }}</div>
          <el-tag
            :type="classroom.status === 'active' ? 'success' : 'info'"
            size="small"
          >
            {{ classroom.status === 'active' ? '进行中' : '已结束' }}
          </el-tag>
        </div>

        <div class="card-body">
          <div class="info-item">
            <el-icon><User /></el-icon>
            <span>{{ classroom.student_count }} 名学生</span>
          </div>
          <div class="info-item">
            <el-icon><Clock /></el-icon>
            <span>{{ formatDate(classroom.created_at) }}</span>
          </div>
        </div>

        <div class="card-footer">
          <el-button
            v-if="classroom.status === 'active'"
            type="primary"
            size="small"
            round
          >
            进入教室
          </el-button>
          <el-button
            v-else
            type="info"
            size="small"
            round
            plain
          >
            查看详情
          </el-button>
        </div>
      </div>

      <!-- 空状态 -->
      <div v-if="classrooms.length === 0" class="empty-state">
        <div class="empty-icon">📚</div>
        <p>暂无班级记录</p>
        <el-button type="primary" @click="router.push('/classroom')">
          开始学习
        </el-button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { classroomApi } from '@/api'

const router = useRouter()
const classrooms = ref([])
const loading = ref(false)

function formatDate(dateStr) {
  if (!dateStr) return ''
  const date = new Date(dateStr)
  return date.toLocaleDateString('zh-CN', {
    month: 'long',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })
}

async function fetchClassrooms() {
  try {
    loading.value = true
    const res = await classroomApi.getList()
    classrooms.value = res.data
  } catch (error) {
    console.error('获取班级列表失败', error)
  } finally {
    loading.value = false
  }
}

function viewClassroom(classroom) {
  if (classroom.status === 'active') {
    router.push('/classroom')
  }
}

onMounted(() => {
  fetchClassrooms()
})
</script>

<style lang="scss" scoped>
.classlist-container {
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

.classroom-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
  max-width: 600px;
  margin: 0 auto;
}

.classroom-card {
  background: rgba(255, 255, 255, 0.95);
  border-radius: 16px;
  padding: 20px;
  cursor: pointer;
  transition: all 0.3s ease;

  &:hover {
    transform: translateY(-4px);
    box-shadow: 0 12px 30px rgba(0, 0, 0, 0.2);
  }

  &.active {
    border-left: 4px solid #4ade80;
  }

  .card-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 16px;

    .classroom-name {
      font-size: 18px;
      font-weight: 600;
      color: #333;
    }
  }

  .card-body {
    display: flex;
    gap: 24px;
    margin-bottom: 16px;

    .info-item {
      display: flex;
      align-items: center;
      gap: 6px;
      color: #666;
      font-size: 14px;
    }
  }

  .card-footer {
    display: flex;
    justify-content: flex-end;
  }
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 16px;

  .empty-icon {
    font-size: 64px;
    margin-bottom: 16px;
  }

  p {
    color: rgba(255, 255, 255, 0.8);
    margin-bottom: 20px;
  }
}
</style>
