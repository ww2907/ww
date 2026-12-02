/**
 * 图片工具：统一把后端返回的 emoji / 图片地址转换成 <img> 可直接使用的 src。
 * 后端 Restaurant / Dish 只有 emoji 字段，订单和会话里连 emoji 都没有，
 * 这里根据名称推断，避免页面出现碎图。
 */

const SHOP_PALETTES = ['#00b894', '#0984e3', '#fab1a0', '#a29bfe', '#fdcb6e', '#00cec9']
const DISH_PALETTES = ['#ff7675', '#fdcb6e', '#55efc4', '#74b9ff', '#fd79a8', '#fab1a0']

const EMOJI_RULES = [
  [/火锅|麻辣烫|串串|冒菜/, '🍲'],
  [/面|粉|米线|拉面|抄手|云吞/, '🍜'],
  [/沙拉|轻食|蔬食|减脂|素食/, '🥗'],
  [/甜|蛋糕|烘焙|糕|布丁/, '🍰'],
  [/咖啡|奶茶|茶饮|茶|饮品|果汁/, '🧋'],
  [/炸鸡|汉堡|快餐|鸡排/, '🍔'],
  [/饺子|包子|馄饨/, '🥟'],
  [/烧烤|烤串|肉串/, '🍢'],
  [/寿司|日料|刺身/, '🍣'],
  [/披萨|匹萨/, '🍕'],
  [/水果|鲜果|果切/, '🍓'],
  [/饭|盖饭|便当|套餐/, '🍚'],
  [/汤|炖|煲/, '🍲'],
]

function hashOf(text) {
  let h = 0
  const s = String(text || '')
  for (let i = 0; i < s.length; i += 1) {
    h = (h * 31 + s.charCodeAt(i)) >>> 0
  }
  return h
}

function escapeXml(value) {
  return String(value).replace(/[<>&"']/g, (c) => ({
    '<': '&lt;',
    '>': '&gt;',
    '&': '&amp;',
    '"': '&quot;',
    "'": '&apos;',
  })[c])
}

function inferEmoji(text) {
  const s = String(text || '')
  for (const [pattern, emoji] of EMOJI_RULES) {
    if (pattern.test(s)) return emoji
  }
  return ''
}

function toEmojiDataUri(emoji, kind, seed) {
  const palettes = kind === 'shop' ? SHOP_PALETTES : DISH_PALETTES
  const bg = palettes[hashOf(seed) % palettes.length]
  const safeEmoji = escapeXml(emoji || (kind === 'shop' ? '🏪' : '🍽️'))
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120" width="120" height="120">`
    + `<rect width="120" height="120" rx="26" fill="${bg}"/>`
    + `<text x="60" y="60" font-family="Apple Color Emoji,Segoe UI Emoji,Noto Color Emoji,sans-serif" `
    + `font-size="64" text-anchor="middle" dominant-baseline="central">${safeEmoji}</text>`
    + `</svg>`
  return `data:image/svg+xml;charset=UTF-8,${encodeURIComponent(svg)}`
}

function imageSrc(item, kind) {
  const fallback = kind === 'shop' ? '🏪' : '🍽️'

  // 直接传字符串时当作名称或 emoji
  if (typeof item === 'string') {
    const s = item.trim()
    if (!s) return toEmojiDataUri(fallback, kind, s)
    if (/^(https?:|data:|\/)/i.test(s)) return s
    return toEmojiDataUri(s.length <= 4 ? s : inferEmoji(s) || fallback, kind, s)
  }

  if (!item || typeof item !== 'object') {
    return toEmojiDataUri(fallback, kind, '')
  }

  const explicit = item.image || item.imageUrl || item.avatar || item.photo || item.cover
  if (typeof explicit === 'string' && explicit.trim()) {
    return explicit.trim()
  }

  if (typeof item.emoji === 'string' && item.emoji.trim()) {
    return toEmojiDataUri(item.emoji.trim(), kind, item.emoji.trim())
  }

  const text = [item.restaurantName, item.dishName, item.name, item.cat, item.category]
    .filter((v) => typeof v === 'string' && v.trim())
    .join(' ')
  return toEmojiDataUri(inferEmoji(text) || fallback, kind, text || item.id || '')
}

export function dishImage(dish) {
  return imageSrc(dish, 'dish')
}

export function shopImage(shop) {
  return imageSrc(shop, 'shop')
}

export function suggestionImage(item) {
  return imageSrc(item, item && item.kind === 'restaurant' ? 'shop' : 'dish')
}

// 兼容早期组件里误写的复数命名
export const suggestImages = suggestionImage
