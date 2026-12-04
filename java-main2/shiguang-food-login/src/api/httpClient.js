import { authHeaders } from './authHeaders'
import { clearSession } from '../store.js'
import { clearAdminSession } from '../store/admin.js'

/** 统一处理登录失效：清本地会话并跳回对应登录页，避免停在「已登录但干什么都失败」的状态。 */
function handleUnauthorized(admin) {
  if (admin) clearAdminSession()
  else clearSession()
  if (typeof window !== 'undefined') {
    const target = admin ? '#/admin-login' : '#/login'
    if (window.location.hash !== target) window.location.hash = target
  }
}

/** 创建带服务端令牌的 axios 实例；admin=true 时使用后台会话令牌。 */
export async function createHttpClient(baseURL, admin = false) {
  const { default: axios } = await import('axios')
  const http = axios.create({
    baseURL,
    timeout: 10000,
    headers: { 'Content-Type': 'application/json', ...authHeaders(admin) }
  })
  http.interceptors.response.use(
    (res) => {
      // 后端业务异常走统一 Result（HTTP 200 + code 401/403），不是 HTTP 状态码。
      const code = res.data && res.data.code
      if (code === 401 || (code === 403 && admin)) {
        handleUnauthorized(admin)
      }
      return res
    },
    (error) => {
      const status = error.response && error.response.status
      if (status === 401 || (status === 403 && admin)) {
        handleUnauthorized(admin)
      }
      return Promise.reject(error)
    }
  )
  return http
}
