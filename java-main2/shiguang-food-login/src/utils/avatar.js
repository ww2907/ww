// ============================================================
// 头像工具：统一处理「自定义图片 / emoji / 文字」三种头像
// ------------------------------------------------------------
// profile.avatar 约定：
//   - data:image/... → 用户上传的自定义头像（base64）
//   - /images/...    → 站内头像素材
//   - emoji 字符串   → 预设表情头像
//   - 空串           → 文字头像（取昵称首字）
// ============================================================

/** 最大原图大小：8MB（压缩前） */
export const MAX_AVATAR_FILE_BYTES = 8 * 1024 * 1024
/** 压缩后边长（正方形，正方形裁切） */
const OUTPUT_SIZE = 160
/** 压缩质量阶梯；从高到低尝试，直到 data URL 长度达标 */
const QUALITY_STEPS = [0.82, 0.7, 0.58, 0.45]
/** data URL 最大字符数（MySQL MEDIUMTEXT 足够，这里留出富余） */
const MAX_DATA_URL_LENGTH = 120000

/**
 * 判断头像值是否为可渲染的图片地址（自定义上传 / 站内图片）
 * 只认 data:image 与站内 /images 路径，避免外部链接带来加载失败或安全问题。
 */
export function isImageAvatar(value) {
  if (!value || typeof value !== 'string') return false
  const v = value.trim()
  // 自定义上传图片 / 站内图片 / DIY 虚拟形象（SVG data URL）
  return /^data:image\/(png|jpe?g|webp|gif);base64,/i.test(v)
    || /^data:image\/svg\+xml[;,]/i.test(v)
    || /^\/images\/[^\s]+$/i.test(v)
}

/**
 * 头像展示文本：图片头像返回空串（由 <img> 渲染），否则返回 emoji 或昵称首字
 */
export function avatarText(avatar, nickname) {
  if (isImageAvatar(avatar)) return ''
  if (avatar && typeof avatar === 'string' && avatar.trim()) return avatar.trim()
  return (nickname || '美').charAt(0).toUpperCase()
}

/**
 * 读取本地图片文件 → 中心正方形裁切 → 压缩为 JPEG data URL。
 * @param {File} file 用户选择的图片文件
 * @returns {Promise<string>} data URL
 */
export function fileToAvatarDataUrl(file) {
  return new Promise((resolve, reject) => {
    if (!file) {
      reject(new Error('请选择图片文件'))
      return
    }
    if (!/^image\/(png|jpe?g|webp|gif)$/i.test(file.type || '')) {
      reject(new Error('仅支持 JPG / PNG / WebP / GIF 图片'))
      return
    }
    if (file.size > MAX_AVATAR_FILE_BYTES) {
      reject(new Error('图片不能超过 8MB'))
      return
    }

    const reader = new FileReader()
    reader.onerror = () => reject(new Error('读取图片失败，请重试'))
    reader.onload = () => {
      const img = new Image()
      img.onerror = () => reject(new Error('图片解析失败，请换一张试试'))
      img.onload = () => {
        try {
          const canvas = document.createElement('canvas')
          canvas.width = OUTPUT_SIZE
          canvas.height = OUTPUT_SIZE
          const ctx = canvas.getContext('2d')
          // 白底，避免透明 PNG 压缩后变黑
          ctx.fillStyle = '#ffffff'
          ctx.fillRect(0, 0, OUTPUT_SIZE, OUTPUT_SIZE)
          // 取短边居中裁切，保证不变形
          const side = Math.min(img.naturalWidth, img.naturalHeight)
          const sx = (img.naturalWidth - side) / 2
          const sy = (img.naturalHeight - side) / 2
          ctx.drawImage(img, sx, sy, side, side, 0, 0, OUTPUT_SIZE, OUTPUT_SIZE)

          let dataUrl = ''
          for (const q of QUALITY_STEPS) {
            dataUrl = canvas.toDataURL('image/jpeg', q)
            if (dataUrl.length <= MAX_DATA_URL_LENGTH) break
          }
          if (dataUrl.length > MAX_DATA_URL_LENGTH) {
            reject(new Error('图片太大，请换一张体积更小的图片'))
            return
          }
          resolve(dataUrl)
        } catch (e) {
          reject(new Error('图片处理失败，请重试'))
        }
      }
      img.src = reader.result
    }
    reader.readAsDataURL(file)
  })
}
