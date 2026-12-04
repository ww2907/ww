import { computed, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getNavTop, getNavBottom, isAdminLoggedIn, canEnterAdmin } from '../store/admin.js'
import { clearSession, session } from '../store.js'
import { logout as authLogout } from '../api/auth.js'

// 四个前台页面共用的导航逻辑：顶部菜单 / 底部 Tab / 后台入口 / 退出
const NAV_PATH = {
  home: '/home',
  food: '/food',
  order: '/orders',
  mine: '/profile'
}

export function useShellNav(initial = 'home') {
  const router = useRouter()
  const route = useRoute()

  // 导航项来自后台「导航管理」配置，四页读取同一份数据，保证顺序与文案一致
  const topNav = computed(() =>
    getNavTop().map((n) => ({ key: n.id, label: n.label, icon: n.icon }))
  )
  const bottomNav = computed(() =>
    getNavBottom().map((n) => ({ key: n.id, label: n.label, icon: n.icon }))
  )

  const activeNav = ref(initial)
  const account = computed(() => session.account || '美食家')

  // 「🛡️ 后台管理」入口只对白名单账号（默认 www）显示
  const showAdmin = computed(() => canEnterAdmin(session.account))

  function setActive(key) {
    activeNav.value = key
  }

  // 返回 true 表示已处理；false 表示该入口尚未开发（页面可自行提示）
  function onNav(item) {
    // 购物车项由 AppNav 内部展开浮层处理，这里只确认已消费，不做路由跳转
    if (item.key === 'cart') return true
    const path = NAV_PATH[item.key]
    if (!path) return false
    activeNav.value = item.key
    if (route.path !== path) router.push(path)
    return true
  }

  function goAdmin() {
    // 双保险：入口已隐藏，这里再挡一次，避免手动调用把非白名单账号带进后台
    if (!showAdmin.value) return false
    router.push(isAdminLoggedIn() ? '/admin' : '/admin-login')
    return true
  }

  async function logout() {
    // 先让服务端令牌失效；失败也继续清本地，不阻塞退出。
    await authLogout()
    clearSession()
    router.push('/login')
  }

  return { topNav, bottomNav, activeNav, account, showAdmin, setActive, onNav, goAdmin, logout }
}
