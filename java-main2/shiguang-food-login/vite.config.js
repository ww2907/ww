import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'

// 开发服务器默认只监听本机；需要局域网访问时通过 .env 的 VITE_LAN_HOST 设置。
// 后端地址同样由环境变量注入，源码不再硬编码内网 IP。
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const host = env.VITE_LAN_HOST || '127.0.0.1'
  const backendPort = env.VITE_BACKEND_PORT || '8081'
  const backendHost = env.VITE_BACKEND_HOST || host

  return {
    plugins: [vue()],
    server: {
      host,
      port: Number(env.VITE_DEV_PORT || 5173),
      strictPort: true,
      proxy: {
        '/api': {
          target: `http://${backendHost}:${backendPort}`,
          changeOrigin: true
        }
      }
    },
    build: {
      sourcemap: false
    }
  }
})
