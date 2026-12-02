// 统一从本地会话读取 token，附到所有需要鉴权的请求上。
// 服务端才是真正的准入边界；localStorage 仅用于携带凭据。

function readSession(key) {
  try {
    return JSON.parse(localStorage.getItem(key) || 'null')
  } catch (e) {
    return null
  }
}

export function authHeaders(admin = false) {
  const session = readSession(admin ? 'shiguang_admin_session' : 'shiguang_session')
  return session && session.token ? { Authorization: `Bearer ${session.token}` } : {}
}

/** 生产构建强制关闭 mock 回退，避免失败时返回假成功数据。 */
export function mockFallbackEnabled(flag) {
  if (import.meta.env.PROD) return false
  return flag !== 'false'
}
