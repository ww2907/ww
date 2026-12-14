// ============================================================
// 虚拟形象 DIY：Q 版小人 SVG 生成引擎（精致版 v2）
// ------------------------------------------------------------
// 相比 v1 的升级：
//   1) 五官拆成「眉毛 / 眼睛 / 鼻子 / 嘴巴 / 腮红」五个独立可选项，
//      每项提供多种样式，可自由组合；
//   2) 所有五官坐标不再写死，而是根据脸型锚点(FACE_METRICS)计算，
//      换脸型时五官自动对齐、间距协调 —— 融合度大幅提升；
//   3) SVG 加入渐变、高光、睫毛、衣领等细节，整体更精致；
//   4) 每个形状类选项都提供真实 SVG 缩略图，所见即所得；
//   5) 完全兼容 v1：旧头像里嵌入的 JSON 配置仍能反解并自动迁移
//      （旧 expression 会映射成一套对应五官），旧字段不会丢失。
//
// 产物仍是 data:image/svg+xml URL，直接存入现有 profile.avatar 字段，
// 全站已有头像展示处自动兼容，无需新增数据库列。
// ============================================================

/** 头像里嵌配置用的标记前缀（SVG <desc> 内），用于从头像反解配置 */
const DIY_DESC_PREFIX = 'shiguang-diy:'

/** DIY 头像使用 SVG data URL，标记前缀，便于识别 */
export const DIY_AVATAR_PREFIX = 'data:image/svg+xml;charset=utf-8,'

// ---------------- 可选项定义 ----------------
// 每项：{ value, label, icon, ... }；颜色项带 color，形状项由渲染函数按 value 绘制

export const DIY_GROUPS = [
  {
    key: 'skin', label: '肤色', icon: '🎨', kind: 'color',
    options: [
      { value: '1', label: '瓷白', color: '#FFE7CE' },
      { value: '2', label: '白皙', color: '#FFE0BD' },
      { value: '3', label: '象牙', color: '#F6D2A9' },
      { value: '4', label: '暖黄', color: '#EFC08A' },
      { value: '5', label: '小麦', color: '#D79B62' },
      { value: '6', label: '健康', color: '#B97540' },
      { value: '7', label: '深棕', color: '#8A5230' },
      { value: '8', label: '酷黑', color: '#5C3626' }
    ]
  },
  {
    key: 'face', label: '脸型', icon: '😊', kind: 'shape',
    options: [
      { value: 'oval', label: '鹅蛋脸' },
      { value: 'round', label: '圆脸' },
      { value: 'baby', label: '娃娃脸' },
      { value: 'long', label: '长脸' },
      { value: 'square', label: '方脸' },
      { value: 'heart', label: '瓜子脸' },
      { value: 'diamond', label: '菱形脸' }
    ]
  },
  {
    key: 'hair', label: '发型', icon: '💇', kind: 'shape',
    options: [
      { value: 'short', label: '短发' },
      { value: 'bangs', label: '齐刘海' },
      { value: 'side', label: '三七分' },
      { value: 'bob', label: '波波头' },
      { value: 'ponytail', label: '马尾' },
      { value: 'twin', label: '双马尾' },
      { value: 'bun', label: '丸子头' },
      { value: 'curly', label: '卷发' },
      { value: 'long', label: '长直发' },
      { value: 'spiky', label: '刺猬头' },
      { value: 'buzz', label: '寸头' },
      { value: 'bald', label: '光头' }
    ]
  },
  {
    key: 'hairColor', label: '发色', icon: '🖌️', kind: 'color',
    options: [
      { value: '#22262B', label: '墨黑', color: '#22262B' },
      { value: '#5B3A2E', label: '棕黑', color: '#5B3A2E' },
      { value: '#8D5524', label: '栗棕', color: '#8D5524' },
      { value: '#C68642', label: '亚麻', color: '#C68642' },
      { value: '#E8C36A', label: '金黄', color: '#E8C36A' },
      { value: '#D96C7B', label: '玫瑰棕', color: '#D96C7B' },
      { value: '#C94F7C', label: '樱粉', color: '#C94F7C' },
      { value: '#4A6FB5', label: '雾蓝', color: '#4A6FB5' },
      { value: '#7D4FA8', label: '紫罗兰', color: '#7D4FA8' },
      { value: '#4FB8A8', label: '薄荷绿', color: '#4FB8A8' },
      { value: '#B0BEC5', label: '银灰', color: '#B0BEC5' }
    ]
  },
  {
    key: 'eyebrow', label: '眉毛', icon: '〰️', kind: 'shape',
    options: [
      { value: 'soft', label: '弯月眉' },
      { value: 'flat', label: '一字眉' },
      { value: 'sharp', label: '剑眉' },
      { value: 'raised', label: '挑眉' },
      { value: 'angry', label: '八字眉' },
      { value: 'short', label: '短眉' },
      { value: 'thick', label: '浓眉' },
      { value: 'none', label: '无眉' }
    ]
  },
  {
    key: 'eyes', label: '眼睛', icon: '👀', kind: 'shape',
    options: [
      { value: 'big', label: '灵动大眼' },
      { value: 'round', label: '圆溜溜' },
      { value: 'almond', label: '杏眼' },
      { value: 'narrow', label: '细长眼' },
      { value: 'phoenix', label: '丹凤眼' },
      { value: 'droopy', label: '下垂眼' },
      { value: 'happy', label: '笑眯眼' },
      { value: 'star', label: '星星眼' },
      { value: 'wide', label: '惊讶眼' },
      { value: 'sleepy', label: '睡眼' },
      { value: 'heart', label: '爱心眼' },
      { value: 'dot', label: '豆豆眼' }
    ]
  },
  {
    key: 'nose', label: '鼻子', icon: '👃', kind: 'shape',
    options: [
      { value: 'small', label: '小巧鼻' },
      { value: 'sharp', label: '挺鼻' },
      { value: 'bulb', label: '圆润鼻' },
      { value: 'point', label: '尖鼻' },
      { value: 'dot', label: '一点鼻' },
      { value: 'none', label: '无鼻' }
    ]
  },
  {
    key: 'mouth', label: '嘴巴', icon: '👄', kind: 'shape',
    options: [
      { value: 'smile', label: '微笑' },
      { value: 'grin', label: '开心大笑' },
      { value: 'pout', label: '嘟嘴' },
      { value: 'purse', label: '抿嘴' },
      { value: 'small', label: '樱桃小嘴' },
      { value: 'wide', label: '咧嘴' },
      { value: 'heart', label: '爱心唇' },
      { value: 'smirk', label: '坏笑' },
      { value: 'o', label: '惊讶嘴' },
      { value: 'none', label: '无嘴' }
    ]
  },
  {
    key: 'blush', label: '腮红', icon: '🌸', kind: 'shape',
    options: [
      { value: 'none', label: '无' },
      { value: 'natural', label: '自然红晕' },
      { value: 'soft', label: '淡淡粉' },
      { value: 'sun', label: '晒伤妆' },
      { value: 'cute', label: '可爱斜纹' },
      { value: 'dimple', label: '小酒窝' }
    ]
  },
  {
    key: 'outfit', label: '衣服', icon: '👕', kind: 'color',
    options: [
      { value: '#00B894', label: '薄荷绿', color: '#00B894' },
      { value: '#0984E3', label: '天空蓝', color: '#0984E3' },
      { value: '#6C5CE7', label: '薰衣草', color: '#6C5CE7' },
      { value: '#E17055', label: '珊瑚橘', color: '#E17055' },
      { value: '#FDCB6E', label: '奶油黄', color: '#FDCB6E' },
      { value: '#E84393', label: '樱花粉', color: '#E84393' },
      { value: '#00CEC9', label: '蒂芙尼', color: '#00CEC9' },
      { value: '#2D3436', label: '酷黑', color: '#2D3436' },
      { value: '#F5F6FA', label: '云朵白', color: '#F5F6FA' }
    ]
  },
  {
    key: 'accessory', label: '配饰', icon: '🕶️', kind: 'shape',
    options: [
      { value: 'none', label: '无配饰' },
      { value: 'glasses', label: '圆框眼镜' },
      { value: 'sunglasses', label: '墨镜' },
      { value: 'cap', label: '棒球帽' },
      { value: 'headphones', label: '耳机' },
      { value: 'bow', label: '蝴蝶结' },
      { value: 'earrings', label: '耳环' },
      { value: 'headband', label: '发带' },
      { value: 'scarf', label: '围巾' },
      { value: 'mask', label: '口罩' },
      { value: 'necklace', label: '项链' },
      { value: 'freckles', label: '雀斑' }
    ]
  },
  {
    key: 'background', label: '背景', icon: '🌈', kind: 'color',
    options: [
      { value: '#D9F2EE', label: '薄荷', color: '#D9F2EE' },
      { value: '#DCF0FB', label: '晴空', color: '#DCF0FB' },
      { value: '#FDE9D9', label: '蜜桃', color: '#FDE9D9' },
      { value: '#E8E2FB', label: '香芋', color: '#E8E2FB' },
      { value: '#FCE9F1', label: '樱粉', color: '#FCE9F1' },
      { value: '#FFF6D8', label: '奶黄', color: '#FFF6D8' },
      { value: '#E8EEF2', label: '雾灰', color: '#E8EEF2' },
      { value: '#2A3B4C', label: '夜幕', color: '#2A3B4C' }
    ]
  }
]

/** 默认搭配 */
export const DEFAULT_DIY = {
  skin: '2',
  face: 'oval',
  hair: 'short',
  hairColor: '#22262B',
  eyebrow: 'soft',
  eyes: 'big',
  nose: 'small',
  mouth: 'smile',
  blush: 'natural',
  outfit: '#00B894',
  accessory: 'none',
  background: '#D9F2EE',
  // 仅用于兼容旧代码读取；渲染以细粒度五官为准
  expression: 'smile'
}

/**
 * 一键心情：一次设定一整套协调的五官组合。
 * 仍保留独立微调能力——点击任一分组可覆盖单项。
 */
export const MOOD_PRESETS = [
  { key: 'happy', label: '开心', emoji: '😄', cfg: { eyebrow: 'soft', eyes: 'happy', nose: 'small', mouth: 'grin', blush: 'natural' } },
  { key: 'gentle', label: '温柔', emoji: '😊', cfg: { eyebrow: 'soft', eyes: 'almond', nose: 'small', mouth: 'smile', blush: 'soft' } },
  { key: 'cool', label: '高冷', emoji: '😎', cfg: { eyebrow: 'sharp', eyes: 'phoenix', nose: 'sharp', mouth: 'smirk', blush: 'none' } },
  { key: 'cute', label: '呆萌', emoji: '🥺', cfg: { eyebrow: 'short', eyes: 'round', nose: 'dot', mouth: 'pout', blush: 'cute' } },
  { key: 'sleepy', label: '困困', emoji: '😴', cfg: { eyebrow: 'flat', eyes: 'sleepy', nose: 'small', mouth: 'small', blush: 'none' } },
  { key: 'shy', label: '害羞', emoji: '😳', cfg: { eyebrow: 'raised', eyes: 'droopy', nose: 'small', mouth: 'purse', blush: 'sun' } }
]

/** 旧 expression -> 五官组合（配置迁移用） */
const MOOD_FROM_EXPRESSION = {
  smile: { eyebrow: 'soft', eyes: 'big', nose: 'small', mouth: 'smile', blush: 'natural' },
  grin: { eyebrow: 'soft', eyes: 'happy', nose: 'small', mouth: 'grin', blush: 'natural' },
  wink: { eyebrow: 'raised', eyes: 'happy', nose: 'small', mouth: 'smile', blush: 'natural' },
  cool: { eyebrow: 'sharp', eyes: 'narrow', nose: 'sharp', mouth: 'smirk', blush: 'none' },
  love: { eyebrow: 'soft', eyes: 'heart', nose: 'small', mouth: 'grin', blush: 'soft' },
  surprised: { eyebrow: 'raised', eyes: 'wide', nose: 'small', mouth: 'o', blush: 'none' },
  sleepy: { eyebrow: 'flat', eyes: 'sleepy', nose: 'small', mouth: 'small', blush: 'none' }
}

/** 肤色 value -> 颜色 */
const SKIN_COLORS = {
  1: '#FFE7CE', 2: '#FFE0BD', 3: '#F6D2A9', 4: '#EFC08A',
  5: '#D79B62', 6: '#B97540', 7: '#8A5230', 8: '#5C3626'
}

/**
 * 脸型锚点：五官定位的唯一数据源。
 * 换脸型时所有五官按这套坐标重排，保证居中、间距协调、不跑偏。
 * cx=脸中心x；eyeGap=单眼到中心的距离；其余为各部件基线 y。
 */
// blushX 按各脸型下半部的实际宽度收紧，避免腮红溢出脸颊边缘
const FACE_METRICS = {
  oval:    { cx: 120, eyeY: 124, eyeGap: 29, browY: 101, noseY: 144, mouthY: 163, blushY: 152, blushX: 44 },
  round:   { cx: 120, eyeY: 127, eyeGap: 27, browY: 105, noseY: 148, mouthY: 167, blushY: 156, blushX: 46 },
  baby:    { cx: 120, eyeY: 128, eyeGap: 28, browY: 106, noseY: 149, mouthY: 168, blushY: 157, blushX: 46 },
  long:    { cx: 120, eyeY: 128, eyeGap: 25, browY: 107, noseY: 152, mouthY: 174, blushY: 158, blushX: 38 },
  square:  { cx: 120, eyeY: 124, eyeGap: 30, browY: 101, noseY: 145, mouthY: 163, blushY: 153, blushX: 48 },
  heart:   { cx: 120, eyeY: 121, eyeGap: 28, browY:  99, noseY: 140, mouthY: 156, blushY: 148, blushX: 35 },
  diamond: { cx: 120, eyeY: 123, eyeGap: 28, browY: 101, noseY: 144, mouthY: 162, blushY: 151, blushX: 35 }
}

const DARK_BG = ['#2A3B4C', '#1F2D3D']

// ---------------- 小工具 ----------------

/** 调亮/调暗 hex 颜色（amt 为正变亮、为负变暗） */
function shade(hex, amt) {
  const h = String(hex || '').replace('#', '')
  if (h.length !== 6) return hex
  let r = parseInt(h.slice(0, 2), 16)
  let g = parseInt(h.slice(2, 4), 16)
  let b = parseInt(h.slice(4, 6), 16)
  r = Math.max(0, Math.min(255, r + amt))
  g = Math.max(0, Math.min(255, g + amt))
  b = Math.max(0, Math.min(255, b + amt))
  return '#' + [r, g, b].map((v) => v.toString(16).padStart(2, '0')).join('')
}

/** 取分组里某 value 的 label（供展示用） */
export function diyLabel(groupKey, value) {
  const g = DIY_GROUPS.find((x) => x.key === groupKey)
  if (!g) return value
  const o = g.options.find((x) => x.value === value)
  return o ? o.label : value
}

/**
 * 补齐/规范化配置：只保留合法 value，缺失项用默认值；
 * 兼容 v1 旧配置（没有细粒度五官字段时，从 expression 迁移一套）。
 */
export function normalizeDiy(config) {
  const src = config && typeof config === 'object' ? config : {}
  const out = {}
  for (const g of DIY_GROUPS) {
    const v = src[g.key]
    out[g.key] = g.options.some((o) => o.value === v) ? v : DEFAULT_DIY[g.key]
  }
  // v1 -> v2 迁移：旧配置有 expression 但没有新五官字段
  const needsMigrate = ('eyebrow' in src) === false && src.expression
  const preset = needsMigrate ? MOOD_FROM_EXPRESSION[src.expression] : null
  if (preset) {
    for (const k of ['eyebrow', 'eyes', 'nose', 'mouth', 'blush']) {
      if (!(k in src)) out[k] = preset[k]
    }
  }
  return out
}

/** 随机搭配 */
export function randomDiy() {
  const out = {}
  for (const g of DIY_GROUPS) {
    out[g.key] = g.options[Math.floor(Math.random() * g.options.length)].value
  }
  return out
}

// ---------------- SVG 绘制 ----------------

/** 判断是否为 DIY 生成的 SVG 头像 */
export function isDiyAvatar(value) {
  return typeof value === 'string' && value.indexOf(DIY_AVATAR_PREFIX) === 0
}

/**
 * 生成 Q 版小人 SVG 字符串。
 * 画布 240x240，人物居中；<desc> 内嵌 JSON 配置，便于从头像反解。
 */
export function buildAvatarSvg(config) {
  const c = normalizeDiy(config)
  const skin = SKIN_COLORS[c.skin] || SKIN_COLORS[2]
  const hairColor = c.hairColor
  const outfit = c.outfit
  const bg = c.background
  const isDarkBg = DARK_BG.indexOf(bg) !== -1
  const ink = isDarkBg ? '#F2F6F8' : '#33454C' // 描边/眉眼颜色
  const m = FACE_METRICS[c.face] || FACE_METRICS.oval
  const desc = `${DIY_DESC_PREFIX}${JSON.stringify(c)}`

  // 渐变定义：让脸/衣服/背景有立体感
  const defs = `
    <defs>
      <linearGradient id="sgBg" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="${shade(bg, 16)}"/>
        <stop offset="100%" stop-color="${shade(bg, -8)}"/>
      </linearGradient>
      <linearGradient id="sgFace" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${shade(skin, 12)}"/>
        <stop offset="100%" stop-color="${shade(skin, -9)}"/>
      </linearGradient>
      <linearGradient id="sgShirt" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${shade(outfit, 20)}"/>
        <stop offset="100%" stop-color="${shade(outfit, -12)}"/>
      </linearGradient>
      <radialGradient id="sgGlow" cx="50%" cy="36%" r="62%">
        <stop offset="0%" stop-color="#ffffff" stop-opacity="0.26"/>
        <stop offset="100%" stop-color="#ffffff" stop-opacity="0"/>
      </radialGradient>
    </defs>`

  // 背景：圆角方 + 柔光 + 装饰光斑
  const bgSvg = `
    <rect x="0" y="0" width="240" height="240" rx="48" fill="url(#sgBg)"/>
    <rect x="0" y="0" width="240" height="240" rx="48" fill="url(#sgGlow)"/>
    <circle cx="32" cy="38" r="28" fill="#ffffff" opacity="0.13"/>
    <circle cx="212" cy="198" r="36" fill="#ffffff" opacity="0.10"/>
    <circle cx="206" cy="36" r="10" fill="#ffffff" opacity="0.20"/>
    <circle cx="40" cy="206" r="6" fill="#ffffff" opacity="0.18"/>`

  // 身体 / 衣服（肩部）+ 领口细节
  const bodySvg = `
    <path d="M34 240 Q38 184 84 170 L156 170 Q202 184 206 240 Z" fill="url(#sgShirt)" stroke="#2C3A40" stroke-width="4" stroke-linejoin="round"/>
    <path d="M100 170 L120 199 L140 170 Z" fill="#ffffff" opacity="0.92"/>
    <path d="M100 170 L120 199 L140 170" fill="none" stroke="#2C3A40" stroke-width="3" stroke-linejoin="round"/>
    <path d="M84 178 Q74 190 72 206" fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round" opacity="0.26"/>`

  // 脖子（用稍暗肤色做出层次）
  const neckSvg = `
    <rect x="105" y="150" width="30" height="30" rx="11" fill="${shade(skin, -10)}" stroke="#2C3A40" stroke-width="3.5"/>`

  // 耳朵（在头发下层，带内耳廓）
  const earPath = `<ellipse cx="60" cy="130" rx="14" ry="17" fill="${skin}" stroke="#2C3A40" stroke-width="3.5"/>
                   <path d="M55 130 Q60 123 65 131" fill="none" stroke="${shade(skin, -22)}" stroke-width="2.5" stroke-linecap="round"/>`
  const earsSvg = `${earPath}<g transform="translate(240,0) scale(-1,1)">${earPath}</g>`

  // 脸（按脸型，带柔和高光）
  const faceSvg = renderFace(c.face, skin)

  // 头发（按发型）
  const hairSvg = renderHair(c.hair, hairColor)

  // 五官（全部按脸型锚点定位）
  const featuresSvg = renderFeatures(c, m, ink, skin)

  // 配饰（叠在最上层）
  const accessorySvg = renderAccessory(c.accessory, ink, m)

  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 240" width="240" height="240"><desc>${desc}</desc>${defs}${bgSvg}${bodySvg}${neckSvg}${earsSvg}${faceSvg}${hairSvg}${featuresSvg}${accessorySvg}</svg>`
}

/** 生成头像 data URL（可直接放入 <img src> 或存 avatar 字段） */
export function buildAvatarDataUrl(config) {
  return DIY_AVATAR_PREFIX + encodeURIComponent(buildAvatarSvg(config))
}

/** 从头像 data URL 反解 DIY 配置；非 DIY 头像返回 null */
export function parseDiyConfig(avatar) {
  if (!isDiyAvatar(avatar)) return null
  try {
    const encoded = avatar.slice(DIY_AVATAR_PREFIX.length)
    const svg = decodeURIComponent(encoded)
    const m = svg.match(/<desc>([^<]*)<\/desc>/)
    if (!m) return null
    const text = m[1]
    if (text.indexOf(DIY_DESC_PREFIX) !== 0) return null
    return normalizeDiy(JSON.parse(text.slice(DIY_DESC_PREFIX.length)))
  } catch (e) {
    return null
  }
}

// ---------------- 脸型的 SVG 片段 ----------------

function renderFace(shape, skin) {
  const fill = 'fill="url(#sgFace)"'
  const stroke = `stroke="#2C3A40" stroke-width="4" stroke-linejoin="round"`
  let outline = ''
  switch (shape) {
    case 'round':
      outline = `<ellipse cx="120" cy="122" rx="70" ry="68"/>`
      break
    case 'baby':
      outline = `<ellipse cx="120" cy="124" rx="72" ry="66"/>`
      break
    case 'long':
      outline = `<ellipse cx="120" cy="122" rx="58" ry="80"/>`
      break
    case 'square':
      outline = `<rect x="58" y="56" width="124" height="134" rx="30"/>`
      break
    case 'heart':
      outline = `<path d="M56 100 Q56 52 120 52 Q184 52 184 100 Q184 148 120 192 Q56 148 56 100 Z"/>`
      break
    case 'diamond':
      outline = `<path d="M120 48 Q180 56 182 112 Q180 158 120 192 Q60 158 58 112 Q60 56 120 48 Z"/>`
      break
    case 'oval':
    default:
      outline = `<ellipse cx="120" cy="120" rx="66" ry="72"/>`
  }
  const shapeEl = outline.replace('/>', ` ${fill} ${stroke}/>`)
  // 额头柔光，增加圆润立体感
  const highlight = `<ellipse cx="100" cy="90" rx="30" ry="18" fill="#ffffff" opacity="0.12" transform="rotate(-24 100 90)"/>`
  return `${shapeEl}${highlight}`
}

// ---------------- 发型的 SVG 片段 ----------------

function renderHair(style, color) {
  const stroke = `stroke="#2C3A40" stroke-width="4" stroke-linejoin="round"`
  const fill = `fill="${color}"`
  const light = `fill="${shade(color, 14)}"`
  const gloss = (d) => `<path d="${d}" fill="none" stroke="#ffffff" stroke-width="5" stroke-linecap="round" opacity="0.16"/>`

  switch (style) {
    case 'bangs': // 齐刘海
      return `
        <path d="M50 116 Q44 48 120 48 Q196 48 190 116 Q182 76 120 76 Q58 76 50 116 Z" ${fill} ${stroke}/>
        <path d="M52 70 Q120 58 188 70 L186 112 Q180 90 120 90 Q60 90 54 112 Z" ${light} ${stroke}/>
        ${gloss('M72 66 Q96 58 124 62')}`
    case 'side': // 三七分
      return `
        <path d="M50 114 Q44 48 120 48 Q196 48 190 114 Q182 74 120 74 Q58 74 50 114 Z" ${fill} ${stroke}/>
        <path d="M54 108 Q70 64 120 68 Q176 72 186 108 Q178 82 148 80 Q96 74 54 108 Z" ${light} ${stroke}/>
        <path d="M118 68 Q150 70 168 96 Q140 82 116 86 Z" ${fill} ${stroke}/>
        ${gloss('M74 66 Q96 58 118 62')}`
    case 'bob': // 波波头
      return `
        <path d="M50 118 Q44 48 120 46 Q196 48 190 118 L188 170 Q176 182 164 170 L168 116 Q164 78 120 78 Q76 78 72 116 L76 170 Q64 182 52 170 Z" ${fill} ${stroke}/>
        <path d="M54 112 Q60 70 120 68 Q180 70 186 112 Q176 84 120 84 Q64 84 54 112 Z" ${light} ${stroke}/>
        ${gloss('M72 72 Q92 60 118 64')}`
    case 'ponytail': // 马尾
      return `
        <path d="M168 104 Q206 92 204 140 Q202 178 176 192 Q192 154 174 122 Z" ${fill} ${stroke}/>
        <path d="M50 112 Q46 48 120 48 Q194 48 190 112 Q182 74 120 74 Q58 74 50 112 Z" ${fill} ${stroke}/>
        <path d="M54 108 Q60 70 120 68 Q180 70 186 108 Q176 82 120 82 Q64 82 54 108 Z" ${light} ${stroke}/>
        <ellipse cx="172" cy="110" rx="16" ry="14" fill="${shade(color, -8)}" ${stroke}/>
        ${gloss('M74 70 Q94 60 118 64')}`
    case 'twin': // 双马尾
      return `
        <ellipse cx="50" cy="108" rx="20" ry="30" ${fill} ${stroke}/>
        <ellipse cx="190" cy="108" rx="20" ry="30" ${fill} ${stroke}/>
        <path d="M50 112 Q46 48 120 48 Q194 48 190 112 Q182 74 120 74 Q58 74 50 112 Z" ${fill} ${stroke}/>
        <path d="M54 108 Q60 70 120 68 Q180 70 186 108 Q176 82 120 82 Q64 82 54 108 Z" ${light} ${stroke}/>
        ${gloss('M74 70 Q94 60 118 64')}`
    case 'bun': // 丸子头
      return `
        <circle cx="120" cy="46" r="30" ${fill} ${stroke}/>
        <path d="M54 108 Q50 50 120 50 Q190 50 186 108 Q178 72 120 72 Q62 72 54 108 Z" ${fill} ${stroke}/>
        <path d="M60 100 Q66 66 120 64 Q174 66 180 100 Q170 76 120 76 Q70 76 60 100 Z" ${light} ${stroke}/>
        ${gloss('M100 32 Q114 26 128 32')}`
    case 'curly': // 卷发
      return `
        ${[54, 84, 120, 156, 186].map((x, i) => `<circle cx="${x}" cy="${60 + (i % 2) * 12}" r="27" ${fill} ${stroke}/>`).join('')}
        <circle cx="64" cy="100" r="21" ${fill} ${stroke}/>
        <circle cx="176" cy="100" r="21" ${fill} ${stroke}/>
        <circle cx="60" cy="52" r="8" fill="#ffffff" opacity="0.14"/>`
    case 'long': // 长直发
      return `
        <path d="M46 116 Q42 46 120 46 Q198 46 194 116 L198 214 Q182 228 166 214 L166 114 Q162 78 120 78 Q78 78 74 114 L74 214 Q58 228 42 214 Z" ${fill} ${stroke}/>
        <path d="M52 112 Q58 70 120 68 Q182 70 188 112 Q178 84 120 84 Q62 84 52 112 Z" ${light} ${stroke}/>
        ${gloss('M74 70 Q94 60 118 64')}`
    case 'spiky': // 刺猬头
      return `
        <path d="M50 110 L42 62 L70 84 L72 44 L98 76 L120 38 L142 76 L168 44 L170 84 L198 62 L190 110 Q182 72 120 72 Q58 72 50 110 Z" ${fill} ${stroke}/>
        ${gloss('M84 62 L92 52')}`
    case 'buzz': // 寸头
      return `
        <path d="M54 110 Q50 56 120 56 Q190 56 186 110 Q180 78 120 78 Q60 78 54 110 Z" ${fill} ${stroke}/>
        <path d="M60 104 Q64 66 120 64 Q176 66 180 104 Q172 80 120 80 Q68 80 60 104 Z" ${light} ${stroke}/>`
    case 'bald': // 光头（仅两侧鬓角）
      return `
        <path d="M54 132 Q52 116 56 104 L64 108 Q58 122 60 136 Z" ${fill} ${stroke}/>
        <path d="M186 132 Q188 116 184 104 L176 108 Q182 122 180 136 Z" ${fill} ${stroke}/>`
    case 'short': // 短发（默认）
    default:
      return `
        <path d="M50 118 Q44 50 120 48 Q196 50 190 118 Q182 78 120 78 Q58 78 50 118 Z" ${fill} ${stroke}/>
        <path d="M54 114 Q60 68 120 66 Q180 68 186 114 Q176 84 120 84 Q64 84 54 114 Z" ${light} ${stroke}/>
        ${gloss('M72 72 Q92 60 118 64')}`
  }
}

// ---------------- 五官总装 ----------------

function renderFeatures(c, m, ink, skin) {
  return (
    renderEyebrow(c.eyebrow, m, ink) +
    renderEyePair(c.eyes, m, ink) +
    renderNose(c.nose, m, ink, skin) +
    renderMouth(c.mouth, m, ink) +
    renderBlush(c.blush, m)
  )
}

/** 画对称部件：只画左侧，右侧用镜像变换复制 */
function mirrorShape(left) {
  return `${left}<g transform="translate(240,0) scale(-1,1)">${left}</g>`
}

// ---------------- 眉毛 ----------------

function renderEyebrow(style, m, ink) {
  const L = m.cx - m.eyeGap
  const Y = m.browY
  // 注意：基础串里不放 stroke-width，避免与各式的宽度覆盖重复定义
  const base = `fill="none" stroke="${ink}" stroke-linecap="round"`
  let left = ''
  switch (style) {
    case 'flat':
      left = `<path d="M${L - 17} ${Y} L${L + 17} ${Y}" ${base} stroke-width="5"/>`
      break
    case 'sharp':
      left = `<path d="M${L - 17} ${Y + 6} L${L + 17} ${Y - 4}" ${base} stroke-width="6"/>`
      break
    case 'raised':
      left = `<path d="M${L - 17} ${Y + 7} Q${L} ${Y - 12} ${L + 17} ${Y - 2}" ${base} stroke-width="5"/>`
      break
    case 'angry':
      left = `<path d="M${L - 17} ${Y - 5} Q${L} ${Y + 1} ${L + 17} ${Y + 7}" ${base} stroke-width="5"/>`
      break
    case 'short':
      left = `<path d="M${L - 11} ${Y + 3} Q${L} ${Y - 5} ${L + 11} ${Y}" ${base} stroke-width="5"/>`
      break
    case 'thick':
      left = `<path d="M${L - 18} ${Y + 4} Q${L} ${Y - 8} ${L + 18} ${Y}" ${base} stroke-width="9"/>`
      break
    case 'none':
      return ''
    case 'soft':
    default:
      left = `<path d="M${L - 17} ${Y + 4} Q${L} ${Y - 8} ${L + 17} ${Y}" ${base} stroke-width="5"/>`
  }
  return mirrorShape(left)
}

// ---------------- 眼睛 ----------------

function renderEyePair(style, m, ink) {
  const L = m.cx - m.eyeGap
  const one = drawEye(L, m.eyeY, style, ink)
  // 高光方向镜像后依然对称自然；爱心/星星等形状本身左右对称
  return mirrorShape(one)
}

/** 单眼绘制，中心 (ex, ey) */
function drawEye(ex, ey, style, ink) {
  const line = `fill="none" stroke="${ink}" stroke-linecap="round"`
  switch (style) {
    case 'round':
      return `<circle cx="${ex}" cy="${ey}" r="11.5" fill="#ffffff" stroke="${ink}" stroke-width="2.8"/>
              <circle cx="${ex}" cy="${ey + 0.5}" r="6.8" fill="${ink}"/>
              <circle cx="${ex - 2.8}" cy="${ey - 3}" r="2.2" fill="#ffffff"/>
              <circle cx="${ex + 3}" cy="${ey + 4}" r="1" fill="#ffffff" opacity="0.7"/>
              <path d="M${ex - 11} ${ey - 5} Q${ex} ${ey - 14} ${ex + 11} ${ey - 5}" ${line} stroke-width="3"/>`
    case 'almond':
      return `<path d="M${ex - 12} ${ey} Q${ex} ${ey - 12} ${ex + 12} ${ey} Q${ex} ${ey + 10} ${ex - 12} ${ey} Z" fill="#ffffff" stroke="${ink}" stroke-width="2.8"/>
              <ellipse cx="${ex}" cy="${ey}" rx="6.2" ry="7.4" fill="${ink}"/>
              <circle cx="${ex - 2.4}" cy="${ey - 3}" r="2" fill="#ffffff"/>
              <path d="M${ex - 12} ${ey} Q${ex} ${ey - 12} ${ex + 12} ${ey}" ${line} stroke-width="3.2"/>`
    case 'narrow':
      return `<path d="M${ex - 12} ${ey} Q${ex} ${ey - 8} ${ex + 12} ${ey} Q${ex} ${ey + 8} ${ex - 12} ${ey} Z" fill="#ffffff" stroke="${ink}" stroke-width="2.6"/>
              <ellipse cx="${ex}" cy="${ey}" rx="4.4" ry="4.2" fill="${ink}"/>
              <path d="M${ex - 12} ${ey} Q${ex} ${ey - 8} ${ex + 12} ${ey}" ${line} stroke-width="3.4"/>`
    case 'phoenix':
      return `<path d="M${ex - 12} ${ey + 5} Q${ex} ${ey - 9} ${ex + 13} ${ey - 6} Q${ex} ${ey + 3} ${ex - 12} ${ey + 5} Z" fill="#ffffff" stroke="${ink}" stroke-width="2.8"/>
              <ellipse cx="${ex + 2}" cy="${ey - 1}" rx="5" ry="4.6" fill="${ink}"/>
              <circle cx="${ex}" cy="${ey - 3}" r="1.6" fill="#ffffff"/>
              <path d="M${ex + 6} ${ey - 9} L${ex + 15} ${ey - 11}" ${line} stroke-width="3"/>`
    case 'droopy':
      return `<path d="M${ex - 12} ${ey - 5} Q${ex} ${ey - 9} ${ex + 12} ${ey + 5} Q${ex} ${ey + 4} ${ex - 12} ${ey - 5} Z" fill="#ffffff" stroke="${ink}" stroke-width="2.8"/>
              <ellipse cx="${ex + 1}" cy="${ey}" rx="5.6" ry="5" fill="${ink}"/>
              <circle cx="${ex - 1.5}" cy="${ey - 2.5}" r="1.8" fill="#ffffff"/>
              <path d="M${ex - 12} ${ey - 5} Q${ex} ${ey - 9} ${ex + 12} ${ey + 5}" ${line} stroke-width="3.2"/>`
    case 'happy':
      return `<path d="M${ex - 12} ${ey + 2} Q${ex} ${ey - 12} ${ex + 12} ${ey + 2}" ${line} stroke-width="4.6"/>
              <path d="M${ex - 11} ${ey + 1} L${ex - 14} ${ey - 5}" ${line} stroke-width="2.6"/>`
    case 'star':
      return `<circle cx="${ex}" cy="${ey}" r="12.5" fill="#ffffff" stroke="${ink}" stroke-width="2.8"/>
              <path d="M${ex} ${ey - 9} L${ex + 2.8} ${ey - 2.8} L${ex + 9} ${ey - 2.8} L${ex + 4} ${ey + 1.8} L${ex + 6} ${ey + 8} L${ex} ${ey + 4} L${ex - 6} ${ey + 8} L${ex - 4} ${ey + 1.8} L${ex - 9} ${ey - 2.8} L${ex - 2.8} ${ey - 2.8} Z" fill="#FFC93C" stroke="${ink}" stroke-width="1.4" stroke-linejoin="round"/>
              <circle cx="${ex - 3}" cy="${ey - 3}" r="1.6" fill="#ffffff"/>`
    case 'wide':
      return `<circle cx="${ex}" cy="${ey}" r="13" fill="#ffffff" stroke="${ink}" stroke-width="3"/>
              <circle cx="${ex}" cy="${ey}" r="5.2" fill="${ink}"/>
              <circle cx="${ex - 2}" cy="${ey - 2.6}" r="1.8" fill="#ffffff"/>
              <path d="M${ex - 13} ${ey - 6} Q${ex} ${ey - 15} ${ex + 13} ${ey - 6}" ${line} stroke-width="2.6"/>`
    case 'sleepy':
      return `<path d="M${ex - 12} ${ey - 1} Q${ex} ${ey + 9} ${ex + 12} ${ey - 1}" ${line} stroke-width="4.2"/>
              <path d="M${ex - 9} ${ey + 5} Q${ex} ${ey + 12} ${ex + 9} ${ey + 5}" ${line} stroke-width="2.4" opacity="0.55"/>`
    case 'heart':
      return `<path d="M${ex} ${ey + 10} C${ex - 16} ${ey - 2} ${ex - 10} ${ey - 13} ${ex} ${ey - 5} C${ex + 10} ${ey - 13} ${ex + 16} ${ey - 2} ${ex} ${ey + 10} Z" fill="#FF4D6D" stroke="${ink}" stroke-width="2"/>
              <path d="M${ex - 6} ${ey - 3} Q${ex - 4} ${ey - 6} ${ex - 1} ${ey - 5}" fill="none" stroke="#ffffff" stroke-width="2.6" stroke-linecap="round" opacity="0.8"/>`
    case 'dot':
      return `<circle cx="${ex}" cy="${ey}" r="5" fill="${ink}"/>`
    case 'big':
    default:
      return `<ellipse cx="${ex}" cy="${ey}" rx="11" ry="13" fill="#ffffff" stroke="${ink}" stroke-width="2.8"/>
              <ellipse cx="${ex + 0.5}" cy="${ey + 1}" rx="7" ry="9" fill="${ink}"/>
              <circle cx="${ex - 2.6}" cy="${ey - 3.5}" r="2.2" fill="#ffffff"/>
              <circle cx="${ex + 3}" cy="${ey + 4}" r="1" fill="#ffffff" opacity="0.7"/>
              <path d="M${ex - 11} ${ey - 5} Q${ex} ${ey - 15} ${ex + 11} ${ey - 5}" ${line} stroke-width="3.2"/>`
  }
}

// ---------------- 鼻子 ----------------

function renderNose(style, m, ink, skin) {
  const x = m.cx
  const y = m.noseY
  const stroke = `stroke="${ink}" stroke-width="2.6" stroke-linejoin="round"`
  switch (style) {
    case 'sharp':
      return `<path d="M${x} ${y - 6} L${x - 6} ${y + 5} Q${x} ${y + 8} ${x + 6} ${y + 5} Z" fill="${skin}" ${stroke}/>`
    case 'bulb':
      return `<ellipse cx="${x}" cy="${y}" rx="8" ry="6" fill="${skin}" ${stroke}/>`
    case 'point':
      return `<path d="M${x - 8} ${y + 4} L${x} ${y - 7} L${x + 8} ${y + 4} Z" fill="${skin}" ${stroke}/>`
    case 'dot':
      return `<circle cx="${x}" cy="${y}" r="3.6" fill="${ink}" opacity="0.75"/>`
    case 'none':
      return ''
    case 'small':
    default:
      return `<ellipse cx="${x}" cy="${y}" rx="5" ry="4" fill="${shade(skin, -12)}" ${stroke}/>`
  }
}

// ---------------- 嘴巴 ----------------

function renderMouth(style, m, ink) {
  const x = m.cx
  const y = m.mouthY
  const line = `fill="none" stroke="${ink}" stroke-linecap="round"`
  switch (style) {
    case 'grin':
      return `<path d="M${x - 18} ${y} Q${x} ${y + 30} ${x + 18} ${y} Z" fill="#7A3B3B" stroke="${ink}" stroke-width="3.6" stroke-linejoin="round"/>
              <path d="M${x - 10} ${y + 16} Q${x} ${y + 9} ${x + 10} ${y + 16} Z" fill="#FF7B8A"/>
              <path d="M${x - 16} ${y + 2} Q${x} ${y + 6} ${x + 16} ${y + 2}" fill="none" stroke="#ffffff" stroke-width="2.6" opacity="0.9"/>`
    case 'pout':
      return `<ellipse cx="${x}" cy="${y}" rx="9" ry="7.5" fill="#E8738A" stroke="${ink}" stroke-width="3.2"/>
              <ellipse cx="${x - 3}" cy="${y - 2}" rx="2.6" ry="1.6" fill="#ffffff" opacity="0.6"/>`
    case 'purse':
      return `<path d="M${x - 11} ${y} Q${x} ${y + 6} ${x + 11} ${y}" ${line} stroke-width="3.8"/>
              <path d="M${x - 11} ${y} Q${x} ${y - 4} ${x + 11} ${y}" ${line} stroke-width="3"/>`
    case 'small':
      return `<path d="M${x - 7} ${y} Q${x} ${y + 9} ${x + 7} ${y}" ${line} stroke-width="4"/>`
    case 'wide':
      return `<path d="M${x - 22} ${y} Q${x} ${y + 20} ${x + 22} ${y}" ${line} stroke-width="4.4"/>`
    case 'heart':
      return `<path d="M${x} ${y + 10} C${x - 14} ${y - 2} ${x - 11} ${y - 9} ${x} ${y - 3} C${x + 11} ${y - 9} ${x + 14} ${y - 2} ${x} ${y + 10} Z" fill="#E0557A" stroke="${ink}" stroke-width="2.6" stroke-linejoin="round"/>`
    case 'smirk':
      return `<path d="M${x - 12} ${y + 3} Q${x + 4} ${y + 11} ${x + 17} ${y - 4}" ${line} stroke-width="4.4"/>`
    case 'o':
      return `<ellipse cx="${x}" cy="${y + 2}" rx="9" ry="12" fill="#7A3B3B" stroke="${ink}" stroke-width="3.6"/>
              <ellipse cx="${x}" cy="${y + 10}" rx="5" ry="3" fill="#FF7B8A"/>`
    case 'none':
      return ''
    case 'smile':
    default:
      return `<path d="M${x - 16} ${y} Q${x} ${y + 16} ${x + 16} ${y}" ${line} stroke-width="4.4"/>`
  }
}

// ---------------- 腮红 ----------------

function renderBlush(style, m) {
  if (style === 'none') return ''
  const bx = m.cx - m.blushX
  const by = m.blushY
  let left = ''
  switch (style) {
    case 'soft':
      left = `<ellipse cx="${bx}" cy="${by}" rx="12" ry="7" fill="#FFA9B6" opacity="0.28"/>`
      break
    case 'sun':
      left = `<path d="M${bx - 11} ${by - 5} h22 M${bx - 11} ${by} h22 M${bx - 11} ${by + 5} h22" fill="none" stroke="#FF8B9A" stroke-width="3" stroke-linecap="round" opacity="0.55"/>`
      break
    case 'cute':
      left = `<path d="M${bx - 10} ${by + 5} L${bx - 2} ${by - 5} M${bx - 3} ${by + 6} L${bx + 5} ${by - 4} M${bx + 4} ${by + 6} L${bx + 11} ${by - 4}" fill="none" stroke="#FF8098" stroke-width="3.2" stroke-linecap="round" opacity="0.55"/>`
      break
    case 'dimple':
      left = `<circle cx="${bx}" cy="${by}" r="5.5" fill="#FF8B9A" opacity="0.6"/>
              <circle cx="${bx + 3}" cy="${by + 4}" r="2" fill="#FF6F8D" opacity="0.7"/>`
      break
    case 'natural':
    default:
      left = `<ellipse cx="${bx}" cy="${by}" rx="13" ry="8" fill="#FF9BA8" opacity="0.42"/>`
  }
  return mirrorShape(left)
}

// ---------------- 配饰的 SVG 片段 ----------------

function renderAccessory(acc, ink, m) {
  const stroke = `stroke="${ink}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"`
  const L = m.cx - m.eyeGap
  const R = m.cx + m.eyeGap
  const Y = m.eyeY
  switch (acc) {
    case 'glasses':
      return `<circle cx="${L}" cy="${Y}" r="24" fill="#ffffff" fill-opacity="0.16" stroke="${ink}" stroke-width="4"/>
              <circle cx="${R}" cy="${Y}" r="24" fill="#ffffff" fill-opacity="0.16" stroke="${ink}" stroke-width="4"/>
              <path d="M${L + 24} ${Y - 2} Q${m.cx} ${Y - 9} ${R - 24} ${Y - 2}" fill="none" ${stroke}/>
              <path d="M${L - 24} ${Y - 4} L${L - 38} ${Y - 9}" fill="none" ${stroke}/>
              <path d="M${R + 24} ${Y - 4} L${R + 38} ${Y - 9}" fill="none" ${stroke}/>`
    case 'sunglasses':
      return `<path d="M${L - 26} ${Y - 10} Q${L} ${Y - 18} ${L + 26} ${Y - 10} L${L + 24} ${Y + 10} Q${L} ${Y + 22} ${L - 24} ${Y + 10} Z" fill="#26343A" ${stroke}/>
              <path d="M${R - 26} ${Y - 10} Q${R} ${Y - 18} ${R + 26} ${Y - 10} L${R + 24} ${Y + 10} Q${R} ${Y + 22} ${R - 24} ${Y + 10} Z" fill="#26343A" ${stroke}/>
              <path d="M${L + 26} ${Y - 8} Q${m.cx} ${Y - 14} ${R - 26} ${Y - 8}" fill="none" ${stroke}/>
              <path d="M${L - 18} ${Y - 6} L${L - 4} ${Y - 9}" fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round" opacity="0.7"/>`
    case 'cap':
      return `<path d="M50 104 Q54 40 120 40 Q186 40 190 104 Z" fill="#E17055" ${stroke}/>
              <path d="M48 104 Q120 92 192 104 Q196 124 176 126 Q120 118 64 126 Q44 124 48 104 Z" fill="#C25A3E" ${stroke}/>
              <circle cx="120" cy="46" r="7" fill="#FDCB6E" ${stroke}/>`
    case 'headphones':
      return `<path d="M48 124 Q46 32 120 32 Q194 32 192 124" fill="none" stroke="${ink}" stroke-width="12" stroke-linecap="round"/>
              <rect x="34" y="112" width="30" height="52" rx="13" fill="#0984E3" ${stroke}/>
              <rect x="176" y="112" width="30" height="52" rx="13" fill="#0984E3" ${stroke}/>`
    case 'bow':
      return `<path d="M120 50 Q86 28 78 58 Q86 74 120 58 Z" fill="#E84393" ${stroke}/>
              <path d="M120 50 Q154 28 162 58 Q154 74 120 58 Z" fill="#E84393" ${stroke}/>
              <circle cx="120" cy="54" r="11" fill="#FDCB6E" ${stroke}/>`
    case 'earrings':
      return `<circle cx="60" cy="152" r="8" fill="#FDCB6E" ${stroke}/>
              <circle cx="180" cy="152" r="8" fill="#FDCB6E" ${stroke}/>`
    case 'headband':
      return `<path d="M52 96 Q54 44 120 44 Q186 44 188 96" fill="none" stroke="#E84393" stroke-width="12" stroke-linecap="round"/>
              <path d="M52 96 Q54 44 120 44 Q186 44 188 96" fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round" opacity="0.35"/>`
    case 'scarf':
      return `<path d="M70 178 Q120 200 170 178 L172 206 Q120 226 68 206 Z" fill="#E17055" ${stroke}/>
              <path d="M158 196 L182 236 L162 240 L142 202 Z" fill="#C25A3E" ${stroke}/>`
    case 'mask':
      return `<path d="M70 140 Q120 152 170 140 L166 180 Q120 202 74 180 Z" fill="#EAF6F5" ${stroke}/>
              <path d="M70 144 L52 132 M170 144 L188 132" fill="none" ${stroke}/>
              <path d="M88 162 Q120 172 152 162" fill="none" stroke="#A9D8D2" stroke-width="3" stroke-linecap="round"/>`
    case 'necklace':
      return `<path d="M96 190 Q120 214 144 190" fill="none" stroke="#F5C542" stroke-width="4" stroke-linecap="round"/>
              <circle cx="120" cy="208" r="6" fill="#FFD166" ${stroke}/>`
    case 'freckles':
      return `<circle cx="${L - 12}" cy="${m.blushY}" r="2.6" fill="#B97540" opacity="0.7"/>
              <circle cx="${L - 3}" cy="${m.blushY + 5}" r="2.2" fill="#B97540" opacity="0.7"/>
              <circle cx="${L + 5}" cy="${m.blushY - 2}" r="2.4" fill="#B97540" opacity="0.7"/>
              <circle cx="${R + 12}" cy="${m.blushY}" r="2.6" fill="#B97540" opacity="0.7"/>
              <circle cx="${R + 3}" cy="${m.blushY + 5}" r="2.2" fill="#B97540" opacity="0.7"/>
              <circle cx="${R - 5}" cy="${m.blushY - 2}" r="2.4" fill="#B97540" opacity="0.7"/>`
    case 'none':
    default:
      return ''
  }
}

// ---------------- 选项缩略图（所见即所得） ----------------

/**
 * 生成某个形状类选项的缩略图 data URL（120x72）。
 * 复用与主形象完全相同的渲染函数，保证"选什么就长什么样"。
 */
export function buildOptionThumb(groupKey, value) {
  const TM = { cx: 60, eyeY: 32, eyeGap: 21, browY: 19, noseY: 43, mouthY: 55, blushY: 48, blushX: 31 }
  const ink = '#33454C'
  let inner = ''
  switch (groupKey) {
    case 'eyebrow':
      inner = renderEyebrow(value, TM, ink)
      break
    case 'eyes':
      inner = renderEyePair(value, TM, ink)
      break
    case 'nose':
      inner = renderNose(value, TM, ink, '#FFE0BD')
      break
    case 'mouth':
      inner = renderMouth(value, TM, ink)
      break
    case 'blush':
      inner = renderBlush(value, TM)
      break
    case 'face': {
      const faceMap = {
        oval: '<ellipse cx="120" cy="120" rx="66" ry="72"/>',
        round: '<ellipse cx="120" cy="122" rx="70" ry="68"/>',
        baby: '<ellipse cx="120" cy="124" rx="72" ry="66"/>',
        long: '<ellipse cx="120" cy="122" rx="58" ry="80"/>',
        square: '<rect x="58" y="56" width="124" height="134" rx="30"/>',
        heart: '<path d="M56 100 Q56 52 120 52 Q184 52 184 100 Q184 148 120 192 Q56 148 56 100 Z"/>',
        diamond: '<path d="M120 48 Q180 56 182 112 Q180 158 120 192 Q60 158 58 112 Q60 56 120 48 Z"/>'
      }
      inner = `<g transform="translate(60,36) scale(0.31) translate(-120,-120)">${(faceMap[value] || faceMap.oval).replace('/>', ' fill="#FFE0BD" stroke="#2C3A40" stroke-width="8"/>')}</g>`
      break
    }
    case 'hair':
      inner = `<g transform="translate(60,30) scale(0.31) translate(-120,-120)">${renderHair(value, '#3A3A3A')}</g>`
      break
    case 'accessory':
      inner = `<g transform="translate(60,36) scale(0.32) translate(-120,-120)">${renderAccessory(value, ink, FACE_METRICS.oval)}</g>`
      break
    default:
      inner = `<circle cx="60" cy="36" r="14" fill="${value}" stroke="#cdeee6" stroke-width="3"/>`
  }
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 72" width="120" height="72">${inner}</svg>`
  return DIY_AVATAR_PREFIX + encodeURIComponent(svg)
}

// ---------------- 上传照片 -> 取主色调生成相似搭配 ----------------

function hexToRgb(hex) {
  const h = String(hex || '').replace('#', '')
  if (h.length !== 6) return [128, 128, 128]
  return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)]
}
function rgbDist2(a, b) {
  const dr = a[0] - b[0], dg = a[1] - b[1], db = a[2] - b[2]
  return dr * dr + dg * dg + db * db
}
/** 从选项里找与 rgb 最接近的 value */
function nearestColor(rgb, options) {
  let best = options[0]
  let bestD = Infinity
  for (const o of options) {
    if (!o.color) continue
    const d = rgbDist2(rgb, hexToRgb(o.color))
    if (d < bestD) { bestD = d; best = o }
  }
  return best ? best.value : null
}

/** 取 canvas 某矩形区域（坐标为 0~1 比例）的平均色 */
function avgRegion(data, w, h, x0, y0, x1, y1) {
  let r = 0, g = 0, b = 0, n = 0
  const xa = Math.max(0, Math.floor(x0 * w)), xb = Math.min(w, Math.ceil(x1 * w))
  const ya = Math.max(0, Math.floor(y0 * h)), yb = Math.min(h, Math.ceil(y1 * h))
  for (let y = ya; y < yb; y += 2) {
    for (let x = xa; x < xb; x += 2) {
      const i = (y * w + x) * 4
      r += data[i]; g += data[i + 1]; b += data[i + 2]; n++
    }
  }
  if (!n) return [235, 205, 180]
  return [Math.round(r / n), Math.round(g / n), Math.round(b / n)]
}

/**
 * 读取上传的图片，取主色调自动生成相近的 DIY 搭配。
 * 纯前端无法真正"识别"五官，这里按人像常见区域取平均色：
 * 面部中央->肤色、头顶->发色、下方->衣服、四角->背景，再映射到最近的可选色。
 * 生成后可继续手动微调。
 */
export function analyzeImageToDiy(file) {
  return new Promise((resolve, reject) => {
    if (!file) { reject(new Error('请选择图片')); return }
    if (!/^image\/(png|jpe?g|webp|gif)$/i.test(file.type || '')) {
      reject(new Error('仅支持 JPG / PNG / WebP / GIF 图片')); return
    }
    const reader = new FileReader()
    reader.onerror = () => reject(new Error('读取图片失败'))
    reader.onload = () => {
      const img = new Image()
      img.onerror = () => reject(new Error('图片解析失败'))
      img.onload = () => {
        try {
          const W = 120, H = 120
          const canvas = document.createElement('canvas')
          canvas.width = W; canvas.height = H
          const ctx = canvas.getContext('2d')
          ctx.drawImage(img, 0, 0, W, H)
          const data = ctx.getImageData(0, 0, W, H).data
          const skinRgb = avgRegion(data, W, H, 0.40, 0.48, 0.60, 0.66)
          const hairRgb = avgRegion(data, W, H, 0.34, 0.08, 0.66, 0.26)
          const outfitRgb = avgRegion(data, W, H, 0.30, 0.78, 0.70, 0.96)
          const bgRgb = [
            avgRegion(data, W, H, 0.02, 0.02, 0.16, 0.16),
            avgRegion(data, W, H, 0.84, 0.02, 0.98, 0.16),
            avgRegion(data, W, H, 0.02, 0.84, 0.16, 0.98),
            avgRegion(data, W, H, 0.84, 0.84, 0.98, 0.98)
          ]
          const bgAvg = [
            Math.round(bgRgb.reduce((s, cc) => s + cc[0], 0) / bgRgb.length),
            Math.round(bgRgb.reduce((s, cc) => s + cc[1], 0) / bgRgb.length),
            Math.round(bgRgb.reduce((s, cc) => s + cc[2], 0) / bgRgb.length)
          ]
          const g = (key) => DIY_GROUPS.find((x) => x.key === key).options
          const skinOpts = Object.keys(SKIN_COLORS).map((k) => ({ value: k, color: SKIN_COLORS[k] }))
          const cfg = normalizeDiy({
            skin: nearestColor(skinRgb, skinOpts),
            hairColor: nearestColor(hairRgb, g('hairColor')),
            outfit: nearestColor(outfitRgb, g('outfit')),
            background: nearestColor(bgAvg, g('background')),
            // 形状类无法从颜色推断，保留默认（用户可再微调）
            face: DEFAULT_DIY.face,
            hair: DEFAULT_DIY.hair,
            eyebrow: DEFAULT_DIY.eyebrow,
            eyes: DEFAULT_DIY.eyes,
            nose: DEFAULT_DIY.nose,
            mouth: DEFAULT_DIY.mouth,
            blush: DEFAULT_DIY.blush,
            accessory: DEFAULT_DIY.accessory
          })
          resolve(cfg)
        } catch (e) {
          reject(new Error('图片分析失败，请换一张试试'))
        }
      }
      img.src = reader.result
    }
    reader.readAsDataURL(file)
  })
}

// ---------------- 本地配置缓存（按账号隔离） ----------------

const DIY_CACHE_PREFIX = 'shiguang_avatar_diy_'
const BANNER_DIY_PREFIX = 'shiguang_banner_diy_'

function cacheKey(account) {
  return DIY_CACHE_PREFIX + (account || 'default')
}
function bannerKey(account) {
  return BANNER_DIY_PREFIX + (account || 'default')
}

/** 读取本地保存的 DIY 配置；没有则返回 null */
export function loadDiyCache(account) {
  try {
    const raw = localStorage.getItem(cacheKey(account))
    if (!raw) return null
    return normalizeDiy(JSON.parse(raw))
  } catch (e) {
    return null
  }
}

/** 保存 DIY 配置到本地 */
export function saveDiyCache(account, config) {
  try {
    localStorage.setItem(cacheKey(account), JSON.stringify(normalizeDiy(config)))
  } catch (e) {
    /* 忽略存储异常 */
  }
}

/** 读取横幅专用形象配置（可不随头像变化） */
export function loadBannerDiy(account) {
  try {
    const raw = localStorage.getItem(bannerKey(account))
    if (!raw) return null
    return normalizeDiy(JSON.parse(raw))
  } catch (e) {
    return null
  }
}

/** 保存横幅专用形象配置 */
export function saveBannerDiy(account, config) {
  try {
    localStorage.setItem(bannerKey(account), JSON.stringify(normalizeDiy(config)))
  } catch (e) {
    /* 忽略存储异常 */
  }
}

/** 清除横幅专用形象配置（恢复为跟随头像） */
export function clearBannerDiy(account) {
  try {
    localStorage.removeItem(bannerKey(account))
  } catch (e) {
    /* 忽略存储异常 */
  }
}
