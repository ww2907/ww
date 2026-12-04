/**
 * 图片工具：把店铺 / 菜品数据转换成 <img> 可直接使用的 src。
 *
 * 图片策略（2026-12-04 更新）：
 *   - 默认使用 public/images 下的免费图库美食照（Wikimedia Commons / Unsplash CC 授权），
 *     按具体菜名匹配；图片统一提亮增艳，贴近外卖菜单的诱人风格；
 *   - 后端若返回同源图片地址（或安全的 data:image/*），优先使用后端字段；
 *   - 外部域名一律拒绝，沿用安全加固时加的白名单；
 *   - 仅在完全没有可识别名称时，才退回彩色 emoji 占位图，避免碎图。
 */

const PHOTO_BASE = '/images/'
const photo = (slug) => `${PHOTO_BASE}${slug}.webp`

/** 顺序敏感：越具体的规则越靠前。slug 均对应 public/images 下实际存在的图 */
const DISH_RULES = [
  // ---- 火锅 / 涮菜：有专属图的优先归位，其余用火锅图 ----
  [/酥肉/, 'fried-pork'],
  [/糍粑/, 'rice-cake'],
  [/鲜切牛肉|肥牛/, 'beef-slices'],
  [/锅|牛油|涮|黄喉|毛肚|鸭肠|虾滑|鱼丸|宽粉|豆皮|蔬菜拼盘/, 'hotpot'],
  // ---- 面 / 馄饨 / 粉面小食 ----
  [/红油抄手|抄手/, 'chili-wonton'],
  [/云吞面|云吞/, 'wonton-soup'],
  [/馄饨/, 'wonton'],
  [/小笼汤包|小笼包|汤包/, 'xiaolongbao'],
  [/排骨面/, 'braised-rib-noodle'],
  [/阳春面/, 'yangchun-noodle'],
  [/葱油拌面|葱油面/, 'scallion-noodle'],
  [/牛肉面|牛肉拉面|肥肠面|酸辣粉|米粉|面条/, 'beef-noodle'],
  [/番茄鸡蛋面|西红柿鸡蛋面/, 'tomato-egg-noodle'],
  [/炸酱面/, 'zhajiang-noodle'],
  [/担担面/, 'dandan-noodle'],
  [/油泼面|拌面/, 'oil-splashed-noodle'],
  [/肠粉/, 'rice-roll'],
  [/粥|汤/, 'congee'],
  [/牛杂/, 'beef-offal'],
  [/豆干|卤味/, 'dried-tofu'],
  [/面/, 'beef-noodle'],
  // ---- 甜点：统一映射到实际存在的甜品照 ----
  [/舒芙蕾|松饼|千层/, 'mille-cake'],
  [/提拉米苏|熔岩|蛋糕/, 'mille-cake'],
  [/布丁|苹果派|派/, 'pudding'],
  [/芋泥|大福|团子/, 'taro'],
  [/纸杯蛋糕/, 'cupcake'],
  [/甜甜圈/, 'donut'],
  [/曲奇/, 'cupcake'],
  [/甜品|甜点/, 'cupcake'],
  // ---- 饮品 ----
  [/杨枝甘露|甘露/, 'mango-pomelo'],
  [/珍珠奶茶|波波|奶绿|奶茶|啵啵杯/, 'milk-tea'],
  [/拿铁|可可/, 'latte'],
  [/美式|冷萃|手冲|深烘|单品|咖啡|可乐/, 'americano'],
  [/葡萄/, 'grape-drink'],
  [/橙汁/, 'orange-juice'],
  [/柠檬/, 'lemonade'],
  [/酸梅汤|乌龙|白桃|椰子水|果汁|茶|饮品/, 'sour-plum-drink'],
  // ---- 轻食 ----
  [/酸奶/, 'greek-yogurt'],
  [/沙拉|藜麦|时蔬碗|能量碗|烤时蔬卷|照烧卷|羽衣甘蓝|三明治/, 'salad'],
  [/浓汤|南瓜/, 'congee'],
  // ---- 快餐炸物 ----
  [/盐酥鸡/, 'salt-crispy-chicken'],
  [/鸡块/, 'chicken-nugget'],
  [/鸡排|炸鸡/, 'fried-chicken'],
  [/香辣鸡翅|鸡翅/, 'chicken-wings'],
  [/薯条/, 'fries'],
  [/薯泥/, 'mashed-potato'],
  [/汉堡|牛肉堡|芝士堡/, 'burger'],
  [/塔可/, 'taco'],
  [/披萨|匹萨/, 'pizza'],
  [/鸡肉卷|卷/, 'chicken-wrap'],
  [/鸡腿饭|盖饭|便当|套餐|饭/, 'chicken-rice'],
  // ---- 兜底：牛肉面图仅用于未知面食，其余交给下面的哈希兜底 ----
  [/米线/, 'beef-noodle']
]

const SHOP_RULES = [
  [/火锅|麻辣|牛油|串串|冒菜|川|渝|蜀/, 'shop-hotpot'],
  [/面|馄饨|云吞|抄手/, 'shop-noodle'],
  [/炸鸡|汉堡|快餐|炸物|薯|披萨/, 'shop-fastfood'],
  [/轻食|沙拉|蔬|纤|绿野|轻氧|能量|素拾|青蔬/, 'shop-light'],
  [/甜|糖|蛋糕|奶油|芋|焙|糕/, 'shop-dessert'],
  [/茶|咖啡|饮品|果|柠|椰|奶茶|鲜果/, 'shop-tea']
]

/** 未知名称时的稳定兜底：按品类分布到已有好图，不用单一图片刷屏 */
const FALLBACK_DISH = [
  'beef-noodle', 'fried-chicken', 'milk-tea', 'hotpot', 'mille-cake', 'salad',
  'burger', 'pudding', 'latte', 'beef-slices', 'wonton', 'chicken-rice',
  'pizza', 'cupcake', 'fries', 'congee'
]
const FALLBACK_SHOP = [
  'shop-noodle', 'shop-hotpot', 'shop-fastfood', 'shop-light', 'shop-dessert', 'shop-tea'
]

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
  [/汤|炖|煲/, '🍲']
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
    "'": '&apos;'
  })[c])
}

/** 外部图片地址白名单：仅允许同源地址与安全的 data:image/* */
function safeImageUrl(raw) {
  const s = String(raw || '').trim()
  if (!s) return ''
  if (/^data:image\/(png|jpe?g|gif|webp|svg\+xml)(;|,)/i.test(s)) return s
  try {
    const origin = typeof location !== 'undefined' ? location.origin : 'http://localhost'
    const url = new URL(s, origin)
    return url.origin === new URL(origin).origin ? s : ''
  } catch (e) {
    return ''
  }
}

/** 后端若直接写本地图片文件名，规整到 /images/ 下 */
function normalizeLocalImage(raw) {
  const s = String(raw || '').trim()
  if (!s) return ''
  if (/^[\w-]+\.webp$/i.test(s)) return `${PHOTO_BASE}${s}`
  return safeImageUrl(s)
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

function photoFor(text, kind) {
  const s = String(text || '').trim()
  if (!s) return ''
  const rules = kind === 'shop' ? SHOP_RULES : DISH_RULES
  for (const [pattern, slug] of rules) {
    if (pattern.test(s)) return photo(slug)
  }
  const all = kind === 'shop' ? FALLBACK_SHOP : FALLBACK_DISH
  return photo(all[hashOf(s) % all.length])
}

function collectText(item, kind) {
  if (typeof item === 'string') return item.trim()
  if (!item || typeof item !== 'object') return ''
  const keys = kind === 'shop'
    ? ['restaurantName', 'shopName', 'name', 'cat', 'category', 'desc']
    : ['dishName', 'name', 'cat', 'category', 'desc']
  return keys
    .map((k) => item[k])
    .filter((v) => typeof v === 'string' && v.trim())
    .join(' ')
}

function imageSrc(item, kind) {
  const fallback = kind === 'shop' ? '🏪' : '🍽️'

  if (typeof item === 'string') {
    const s = item.trim()
    const local = normalizeLocalImage(s)
    if (local) return local
    if (!s) return toEmojiDataUri(fallback, kind, s)
    if (s.length <= 4 && /\p{Extended_Pictographic}/u.test(s)) {
      return toEmojiDataUri(s, kind, s)
    }
    return photoFor(s, kind)
  }

  if (!item || typeof item !== 'object') {
    return toEmojiDataUri(fallback, kind, '')
  }

  const explicit = item.image || item.imageUrl || item.avatar || item.photo || item.cover
  if (typeof explicit === 'string' && explicit.trim()) {
    const safe = normalizeLocalImage(explicit)
    if (safe) return safe
  }

  const text = collectText(item, kind)
  if (text) return photoFor(text, kind)

  if (typeof item.emoji === 'string' && item.emoji.trim()) {
    return toEmojiDataUri(item.emoji.trim(), kind, item.emoji.trim())
  }
  return toEmojiDataUri(fallback, kind, item.id || '')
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
