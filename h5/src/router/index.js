import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  {
    path: '/',
    redirect: '/login'
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Login.vue')
  },
  {
    path: '/classroom',
    name: 'Classroom',
    component: () => import('@/views/Classroom.vue')
  },
  {
    path: '/classrooms',
    name: 'ClassList',
    component: () => import('@/views/ClassList.vue')
  },
  {
    path: '/my',
    name: 'MyProfile',
    component: () => import('@/views/MyProfile.vue')
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// 路由守卫
router.beforeEach((to, from, next) => {
  const studentId = localStorage.getItem('student_id')
  if (to.path !== '/login' && !studentId) {
    next('/login')
  } else {
    next()
  }
})

export default router
