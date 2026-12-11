import { useRouter } from 'vue-router'

/**
 * 通用的「返回上一级」逻辑。
 *
 * 行为：
 *  - 若存在站内上一级记录（用户是从别的页面跳过来的），router.back() 回到真正的来源页；
 *  - 若没有上一级（直接打开链接 / 新会话 / 历史被清空），回退到调用方给的兜底路径。
 *
 * 说明：Vue Router 4 会把「上一跳」的 URL 记在 history.state.back，
 * 其值为 null 即表示当前没有可返回的来源页。用它可以避免直接 router.back()
 * 在无历史时什么都不发生（或跳出站点）的问题。
 *
 * @param {string} fallback 无上一级时要去的兜底路径
 */
export function useGoBack(fallback = '/home') {
  const router = useRouter()

  function goBack() {
    const routerState = router.options?.history?.state
    const state = routerState || (typeof window !== 'undefined' ? window.history.state : null)
    if (state && state.back) {
      router.back()
    } else {
      router.replace(fallback)
    }
  }

  return { goBack }
}
