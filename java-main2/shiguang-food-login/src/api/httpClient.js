import { authHeaders } from './authHeaders'

/** 创建带服务端令牌的 axios 实例；admin=true 时使用后台会话令牌。 */
export async function createHttpClient(baseURL, admin = false) {
  const { default: axios } = await import('axios')
  const http = axios.create({
    baseURL,
    timeout: 10000,
    headers: { 'Content-Type': 'application/json', ...authHeaders(admin) }
  })
  http.interceptors.response.use(
    (res) => res,
    (error) => {
      if (error.response && error.response.status === 401) {
        clearExpiredSession(admin)
      }
      return Promise.reject(error)
    }
  )
  return http
}

function clearExpiredSession(admin) {
  const key = admin ? 'shiguang_admin_session' : 'shiguang_session'
  try {
    localStorage.removeItem(key)
  } catch (e) {
    /* ignore */
  }
}
