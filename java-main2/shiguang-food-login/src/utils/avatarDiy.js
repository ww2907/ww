// ============================================================
// 虚拟形象 DIY：Q 版小人 SVG 生成引擎
// ------------------------------------------------------------
// 设计要点：
//   1) 用分层 SVG 画一个 Q 版小人，肤色 / 脸型 / 发型 / 发色 /
//      眼睛 / 表情 / 衣服 / 配饰 / 背景全部参数化，任意组合实时生成；
//   2) 最终产物是一个 data:image/svg+xml;... 字符串，直接存进
//      现有 profile.avatar 字段——全站已有头像展示处自动兼容，
//      无需新增数据库列；
//   3) DIY 配置额外以 JSON 形式存一份在 localStorage（按账号隔离），
//      便于用户再次打开捏脸时恢复上次搭配；SVG 内也嵌了配置，
//      即使换设备/清缓存，从头像本身也能还原搭配继续编辑。
//   4) 支持从上传的照片取主色调，自动生成一份相近的搭配；
//      横幅形象可独立于头像保存（选择不替换头像时）。
// ============================================================

/** 头像里嵌配置用的标记前缀（SVG <desc> 内），用于从头像反解配置 */
const DIY_DESC_PREFIX = 'shiguang-diy:'

/** DIY 头像使用 SVG data URL，标记前缀，便于识别 */
export const DIY_AVATAR_PREFIX = 'data:image/svg+xml;charset=utf-8,'

// ---------------- 可选项定义 ----------------
// 每项：{ value, label, ... }；颜色项带 color，形状项由渲染函数按 value 绘制

export const DIY_GROUPS = [
  {
    key: 'skin',
    label: '肤色',
    options: [
      { value: '1', label: '白皙', color: '#FFE0BD' },
      { value: '2', label: '象牙', color: '#F6D2A9' },
      { value: '3', label: '暖黄', color: '#EFC08A' },
      { value: '4', label: '小麦', color: '#D79B62' },
      { value: '5', label: '健康', color: '#B97540' },
      { value: '6', label: '深棕', color: '#8A5230' },
      { value: '7', label: '酷黑', color: '#5C3626' }
    ]
  },
  {
    key: 'face',
    label: '脸型',
    options: [
      { value: 'oval', label: '鹅蛋脸' },
      { value: 'round', label: '圆脸' },
      { value: 'long', label: '长脸' },
      { value: 'square', label: '方脸' },
      { value: 'heart', label: '瓜子脸' }
    ]
  },
  {
    key: 'hair',
    label: '发型',
    options: [
      { value: 'short', label: '短发' },
      { value: 'bob', label: '波波头' },
      { value: 'ponytail', label: '马尾' },
      { value: 'bun', label: '丸子头' },
      { value: 'curly', label: '卷发' },
      { value: 'long', label: '长直发' },
      { value: 'spiky', label: '刺猬头' },
      { value: 'bald', label: '光头' }
    ]
  },
  {
    key: 'hairColor',
    label: '发色',
    options: [
      { value: '#2B2B2B', label: '墨黑', color: '#2B2B2B' },
      { value: '#5B3A2E', label: '棕黑', color: '#5B3A2E' },
      { value: '#8D5524', label: '栗棕', color: '#8D5524' },
      { value: '#C68642', label: '亚麻', color: '#C68642' },
      { value: '#E8C36A', label: '金黄', color: '#E8C36A' },
      { value: '#C94F7C', label: '樱粉', color: '#C94F7C' },
      { value: '#4A6FB5', label: '雾蓝', color: '#4A6FB5' },
      { value: '#7D4FA8', label: '紫罗兰', color: '#7D4FA8' }
    ]
  },
  {
    key: 'eyes',
    label: '眼睛',
    options: [
      { value: 'big', label: '大眼' },
      { value: 'round', label: '圆眼' },
      { value: 'narrow', label: '细长眼' },
      { value: 'happy', label: '笑眯眯' }
    ]
  },
  {
    key: 'expression',
    label: '表情',
    options: [
      { value: 'smile', label: '微笑' },
      { value: 'grin', label: '开心' },
      { value: 'wink', label: '眨眼' },
      { value: 'cool', label: '酷酷' },
      { value: 'love', label: '爱心眼' },
      { value: 'surprised', label: '惊讶' },
      { value: 'sleepy', label: '困困' }
    ]
  },
  {
    key: 'outfit',
    label: '衣服',
    options: [
      { value: '#00B894', label: '薄荷绿', color: '#00B894' },
      { value: '#0984E3', label: '天空蓝', color: '#0984E3' },
      { value: '#6C5CE7', label: '薰衣草', color: '#6C5CE7' },
      { value: '#E17055', label: '珊瑚橘', color: '#E17055' },
      { value: '#FDCB6E', label: '奶油黄', color: '#FDCB6E' },
      { value: '#E84393', label: '樱花粉', color: '#E84393' },
      { value: '#2D3436', label: '酷黑', color: '#2D3436' },
      { value: '#FFFFFF', label: '云朵白', color: '#FFFFFF' }
    ]
  },
  {
    key: 'accessory',
    label: '配饰',
    options: [
      { value: 'none', label: '无' },
      { value: 'glasses', label: '圆框眼镜' },
      { value: 'sunglasses', label: '墨镜' },
      { value: 'cap', label: '棒球帽' },
      { value: 'earrings', label: '耳环' },
      { value: 'headphones', label: '耳机' },
      { value: 'bow', label: '蝴蝶结' },
      { value: 'scarf', label: '围巾' }
    ]
  },
  {
    key: 'background',
    label: '背景',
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
  skin: '1',
  face: 'oval',
  hair: 'short',
  hairColor: '#2B2B2B',
  eyes: 'big',
  expression: 'smile',
  outfit: '#00B894',
  accessory: 'none',
  background: '#D9F2EE'
}

/** 肤色 value -> 颜色 */
const SKIN_COLORS = {
  1: '#FFE0BD', 2: '#F6D2A9', 3: '#EFC08A', 4: '#D79B62',
  5: '#B97540', 6: '#8A5230', 7: '#5C3626'
}

/** 取分组里某 value 的 label（供展示用） */
export function diyLabel(groupKey, value) {
  const g = DIY_GROUPS.find((x) => x.key === groupKey)
  if (!g) return value
  const o = g.options.find((x) => x.value === value)
  return o ? o.label : value
}

/** 补齐/规范化配置：只保留合法 value，缺失项用默认值（兼容旧配置没有新字段的情况） */
export function normalizeDiy(config) {
  const src = config && typeof config === 'object' ? config : {}
  const out = {}
  for (const g of DIY_GROUPS) {
    const v = src[g.key]
    out[g.key] = g.options.some((o) => o.value === v) ? v : DEFAULT_DIY[g.key]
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
  const skin = SKIN_COLORS[c.skin] || SKIN_COLORS[1]
  const hairColor = c.hairColor
  const outfit = c.outfit
  const bg = c.background
  const isDarkBg = ['#2A3B4C'].indexOf(bg) !== -1
  const ink = isDarkBg ? '#F2F6F8' : '#3A4A52' // 描边/眉眼颜色
  const desc = `${DIY_DESC_PREFIX}${JSON.stringify(c)}`

  // 背景：圆角方 + 几处装饰光斑
  const bgSvg = `
    <rect x="0" y="0" width="240" height="240" rx="48" fill="${bg}"/>
    <circle cx="34" cy="40" r="26" fill="#ffffff" opacity="0.16"/>
    <circle cx="210" cy="196" r="34" fill="#ffffff" opacity="0.12"/>
    <circle cx="206" cy="38" r="10" fill="#ffffff" opacity="0.22"/>`

  // 身体 / 衣服（肩部）
  const bodySvg = `
    <path d="M40 240 Q42 186 82 172 L158 172 Q198 186 200 240 Z" fill="${outfit}" stroke="#2C3A40" stroke-width="4" stroke-linejoin="round"/>
    <path d="M100 172 L88 196 L100 210 L112 196 Z" fill="#ffffff" opacity="0.85"/>`

  // 脖子
  const neckSvg = `
    <rect x="104" y="150" width="32" height="30" rx="10" fill="${skin}" stroke="#2C3A40" stroke-width="3.5"/>`

  // 耳朵（在头发下层）
  const earsSvg = `
    <circle cx="62" cy="128" r="14" fill="${skin}" stroke="#2C3A40" stroke-width="3.5"/>
    <circle cx="178" cy="128" r="14" fill="${skin}" stroke="#2C3A40" stroke-width="3.5"/>`

  // 脸（按脸型）
  const faceSvg = renderFace(c.face, skin)

  // 头发（按发型）
  const hairSvg = renderHair(c.hair, hairColor, c.accessory)

  // 五官（表情 + 眼型）
  const faceFeatureSvg = renderExpression(c.expression, c.eyes, ink)

  // 配饰（眼镜/帽子/耳环等，叠在最上层）
  const accessorySvg = renderAccessory(c.accessory, ink)

  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 240" width="240" height="240"><desc>${desc}</desc>${bgSvg}${bodySvg}${neckSvg}${earsSvg}${faceSvg}${hairSvg}${faceFeatureSvg}${accessorySvg}</svg>`
}

/** 生成头像 data URL（可直接放入 <img src> 或存 avatar 字段） */
export function buildAvatarDataUrl(config) {
  const svg = buildAvatarSvg(config)
  // 用 encodeURIComponent 而非 base64：体积更小、可读、浏览器兼容性好
  return DIY_AVATAR_PREFIX + encodeURIComponent(svg)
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
  const s = `fill="${skin}" stroke="#2C3A40" stroke-width="4" stroke-linejoin="round"`
  switch (shape) {
    case 'round': // 圆脸
      return `<ellipse cx="120" cy="120" rx="70" ry="68" ${s}/>`
    case 'long': // 长脸
      return `<ellipse cx="120" cy="120" rx="58" ry="78" ${s}/>`
    case 'square': // 方脸（圆角矩形感）
      return `<path d="M62 62 Q62 54 70 54 L170 54 Q178 54 178 62 L178 178 Q178 186 170 186 L70 186 Q62 186 62 178 Z" ${s}/>`
    case 'heart': // 瓜子脸（上宽下尖）
      return `<path d="M56 104 Q56 52 120 52 Q184 52 184 104 Q184 150 120 192 Q56 150 56 104 Z" ${s}/>`
    case 'oval': // 鹅蛋脸（默认）
    default:
      return `<ellipse cx="120" cy="120" rx="66" ry="70" ${s}/>`
  }
}

// ---------------- 发型的 SVG 片段 ----------------

function renderHair(style, color, accessory) {
  const stroke = `stroke="#2C3A40" stroke-width="4" stroke-linejoin="round"`
  const fill = `fill="${color}"`
  // 帽子会盖住头顶，此时刘海仍保留但简化
  switch (style) {
    case 'bob': // 波波头：齐刘海 + 两侧到下巴
      return `
        <path d="M52 120 Q46 52 120 50 Q194 52 188 120 Q188 158 176 168 L172 118 Q168 78 120 78 Q72 78 68 118 L64 168 Q52 158 52 120 Z" ${fill} ${stroke}/>
        <path d="M56 116 Q60 74 120 72 Q180 74 184 116 Q182 88 120 88 Q58 88 56 116 Z" ${fill} ${stroke}/>`
    case 'ponytail': // 马尾：头顶弧 + 侧后马尾
      return `
        <path d="M170 108 Q206 96 202 138 Q200 172 178 184 Q190 150 176 124 Z" ${fill} ${stroke}/>
        <path d="M52 112 Q48 50 120 50 Q192 50 188 112 Q182 74 120 74 Q58 74 52 112 Z" ${fill} ${stroke}/>
        <ellipse cx="176" cy="112" rx="16" ry="14" ${fill} ${stroke}/>`
    case 'bun': // 丸子头：头顶圆髻
      return `
        <circle cx="120" cy="52" r="30" ${fill} ${stroke}/>
        <path d="M54 108 Q50 52 120 52 Q190 52 186 108 Q178 72 120 72 Q62 72 54 108 Z" ${fill} ${stroke}/>`
    case 'curly': // 卷发：一簇圆形卷
      return `
        ${[54, 82, 120, 158, 186].map((x, i) => `<circle cx="${x}" cy="${64 + (i % 2) * 12}" r="26" ${fill} ${stroke}/>`).join('')}
        <circle cx="66" cy="98" r="20" ${fill} ${stroke}/>
        <circle cx="174" cy="98" r="20" ${fill} ${stroke}/>`
    case 'long': // 长直发：披肩
      return `
        <path d="M48 118 Q44 48 120 48 Q196 48 192 118 L196 210 Q180 224 166 210 L166 116 Q162 80 120 80 Q78 80 74 116 L74 210 Q60 224 44 210 Z" ${fill} ${stroke}/>
        <path d="M52 114 Q56 74 120 72 Q184 74 188 114 Q184 86 120 86 Q56 86 52 114 Z" ${fill} ${stroke}/>`
    case 'spiky': // 刺猬头：尖角
      return `
        <path d="M50 110 L44 66 L70 86 L74 48 L98 78 L120 42 L142 78 L166 48 L170 86 L196 66 L190 110 Q182 74 120 74 Q58 74 50 110 Z" ${fill} ${stroke}/>`
    case 'bald': // 光头：仅两侧一点鬓角
      return `<path d="M54 132 Q52 118 56 106 L64 110 Q58 124 60 136 Z" ${fill} ${stroke}/>
              <path d="M186 132 Q188 118 184 106 L176 110 Q182 124 180 136 Z" ${fill} ${stroke}/>`
    case 'short': // 短发（默认）：圆润刘海
    default:
      return `
        <path d="M52 112 Q46 50 120 50 Q194 50 188 112 Q180 76 120 76 Q60 76 52 112 Z" ${fill} ${stroke}/>
        <path d="M56 108 Q64 70 120 70 Q176 70 184 108 Q176 84 120 84 Q64 84 56 108 Z" ${fill} ${stroke}/>`
  }
}

// ---------------- 眼睛的 SVG 片段 ----------------

/** 基础眼型（用于微笑/酷等表情），eyes 决定形状 */
function renderBaseEyes(style, ink) {
  const L = 92, R = 148, Y = 126
  switch (style) {
    case 'round': // 圆眼：小圆点
      return `<circle cx="${L}" cy="${Y}" r="7" fill="${ink}"/><circle cx="${R}" cy="${Y}" r="7" fill="${ink}"/>
              <circle cx="${L - 2}" cy="${Y - 2}" r="2" fill="#fff"/><circle cx="${R - 2}" cy="${Y - 2}" r="2" fill="#fff"/>`
    case 'narrow': // 细长眼
      return `<ellipse cx="${L}" cy="${Y}" rx="11" ry="4.5" fill="${ink}"/><ellipse cx="${R}" cy="${Y}" rx="11" ry="4.5" fill="${ink}"/>`
    case 'happy': // 笑眯眯（弯眼）
      return `<path d="M${L - 13} ${Y} Q${L} ${Y - 12} ${L + 13} ${Y}" stroke="${ink}" stroke-width="5" stroke-linecap="round" fill="none"/>
              <path d="M${R - 13} ${Y} Q${R} ${Y - 12} ${R + 13} ${Y}" stroke="${ink}" stroke-width="5" stroke-linecap="round" fill="none"/>`
    case 'big': // 大眼（默认）
    default:
      return `<circle cx="${L}" cy="${Y}" r="9" fill="${ink}"/><circle cx="${R}" cy="${Y}" r="9" fill="${ink}"/>
              <circle cx="${L - 2.5}" cy="${Y - 3}" r="3" fill="#fff"/><circle cx="${R - 2.5}" cy="${Y - 3}" r="3" fill="#fff"/>`
  }
}

// ---------------- 表情的 SVG 片段 ----------------

function renderExpression(expr, eyes, ink) {
  const eyeStroke = `stroke="${ink}" stroke-width="5" stroke-linecap="round" fill="none"`
  const browStroke = `stroke="${ink}" stroke-width="4.5" stroke-linecap="round" fill="none"`
  let eyesSvg = ''
  let brows = ''
  let mouth = ''
  let extra = ''

  switch (expr) {
    case 'grin': // 大笑：眯眼 + 张嘴（眯眼不受眼型影响）
      brows = `<path d="M76 104 Q92 96 106 104" ${browStroke}/><path d="M134 104 Q148 96 162 104" ${browStroke}/>`
      eyesSvg = `<path d="M78 126 Q92 112 106 126" ${eyeStroke}/><path d="M134 126 Q148 112 162 126" ${eyeStroke}/>`
      mouth = `<path d="M100 156 Q120 184 140 156 Z" fill="#7A3B3B" stroke="${ink}" stroke-width="4" stroke-linejoin="round"/>
               <path d="M106 160 Q120 172 134 160 Z" fill="#FF7B8A"/>`
      extra = `<ellipse cx="78" cy="150" rx="14" ry="8" fill="#FF9BA8" opacity="0.5"/>
               <ellipse cx="162" cy="150" rx="14" ry="8" fill="#FF9BA8" opacity="0.5"/>`
      break
    case 'wink': // 眨眼（左眼用眼型，右眼闭）
      brows = `<path d="M76 104 Q92 98 106 104" ${browStroke}/><path d="M134 102 Q148 94 162 102" ${browStroke}/>`
      eyesSvg = `<path d="M79 126 Q92 134 105 126" ${eyeStroke}/><circle cx="148" cy="126" r="9" fill="${ink}"/>`
      mouth = `<path d="M104 158 Q120 172 136 156" ${eyeStroke}/>`
      break
    case 'cool': // 酷：斜眉 + 眼型 + 单边笑
      brows = `<path d="M76 100 L108 108" ${browStroke}/><path d="M132 108 L164 100" ${browStroke}/>`
      eyesSvg = renderBaseEyes(eyes, ink)
      mouth = `<path d="M104 162 Q122 170 138 154" ${eyeStroke}/>`
      break
    case 'love': // 爱心眼（不受眼型影响）
      brows = `<path d="M76 104 Q92 96 106 104" ${browStroke}/><path d="M134 104 Q148 96 162 104" ${browStroke}/>`
      eyesSvg = `<path d="M92 138 C74 124 78 112 88 114 Q92 115 92 120 Q92 115 96 114 C106 112 110 124 92 138 Z" fill="#FF4D6D"/>
                 <path d="M148 138 C130 124 134 112 144 114 Q148 115 148 120 Q148 115 152 114 C162 112 166 124 148 138 Z" fill="#FF4D6D"/>`
      mouth = `<path d="M104 158 Q120 176 136 158 Z" fill="#7A3B3B" stroke="${ink}" stroke-width="4" stroke-linejoin="round"/>`
      break
    case 'surprised': // 惊讶（不受眼型影响）
      brows = `<path d="M78 98 Q92 90 106 98" ${browStroke}/><path d="M134 98 Q148 90 162 98" ${browStroke}/>`
      eyesSvg = `<circle cx="92" cy="126" r="11" fill="#fff" stroke="${ink}" stroke-width="4"/><circle cx="92" cy="126" r="4" fill="${ink}"/>
                 <circle cx="148" cy="126" r="11" fill="#fff" stroke="${ink}" stroke-width="4"/><circle cx="148" cy="126" r="4" fill="${ink}"/>`
      mouth = `<ellipse cx="120" cy="162" rx="12" ry="15" fill="#7A3B3B" stroke="${ink}" stroke-width="4"/>`
      break
    case 'sleepy': // 困困（闭眼，不受眼型影响）
      brows = `<path d="M78 106 Q92 112 106 106" ${browStroke}/><path d="M134 106 Q148 112 162 106" ${browStroke}/>`
      eyesSvg = `<path d="M78 126 Q92 136 106 126" ${eyeStroke}/><path d="M134 126 Q148 136 162 126" ${eyeStroke}/>`
      mouth = `<ellipse cx="120" cy="164" rx="8" ry="6" fill="${ink}"/>`
      extra = `<text x="176" y="74" font-size="30" fill="${ink}" font-family="sans-serif" opacity="0.7">z</text>
               <text x="196" y="54" font-size="20" fill="${ink}" font-family="sans-serif" opacity="0.5">z</text>`
      break
    case 'smile': // 微笑（默认）：眼型 + 弯嘴 + 腮红
    default:
      brows = `<path d="M76 104 Q92 96 106 104" ${browStroke}/><path d="M134 104 Q148 96 162 104" ${browStroke}/>`
      eyesSvg = renderBaseEyes(eyes, ink)
      mouth = `<path d="M104 158 Q120 174 136 158" ${eyeStroke}/>`
      extra = `<ellipse cx="76" cy="150" rx="12" ry="7" fill="#FF9BA8" opacity="0.42"/>
               <ellipse cx="164" cy="150" rx="12" ry="7" fill="#FF9BA8" opacity="0.42"/>`
  }
  return `${brows}${eyesSvg}${mouth}${extra}`
}

// ---------------- 配饰的 SVG 片段 ----------------

function renderAccessory(acc, ink) {
  const stroke = `stroke="${ink}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"`
  switch (acc) {
    case 'glasses':
      return `<circle cx="92" cy="126" r="24" fill="#ffffff" fill-opacity="0.18" ${stroke}/>
              <circle cx="148" cy="126" r="24" fill="#ffffff" fill-opacity="0.18" ${stroke}/>
              <path d="M116 124 Q120 118 124 124" ${stroke}/>
              <path d="M68 122 L52 118" ${stroke}/><path d="M172 122 L188 118" ${stroke}/>`
    case 'sunglasses':
      return `<path d="M66 116 Q92 108 116 116 L114 136 Q92 148 70 136 Z" fill="#26343A" ${stroke}/>
              <path d="M124 116 Q148 108 174 116 L170 136 Q148 148 126 136 Z" fill="#26343A" ${stroke}/>
              <path d="M116 118 Q120 114 124 118" ${stroke}/>
              <path d="M70 120 L86 116" stroke="#fff" stroke-width="3" stroke-linecap="round" opacity="0.7"/>`
    case 'cap':
      return `<path d="M50 104 Q54 40 120 40 Q186 40 190 104 Z" fill="#E17055" ${stroke}/>
              <path d="M48 104 Q120 92 192 104 Q196 124 176 126 Q120 118 64 126 Q44 124 48 104 Z" fill="#C25A3E" ${stroke}/>
              <circle cx="120" cy="46" r="7" fill="#FDCB6E" ${stroke}/>`
    case 'earrings':
      return `<circle cx="62" cy="150" r="8" fill="#FDCB6E" ${stroke}/>
              <circle cx="178" cy="150" r="8" fill="#FDCB6E" ${stroke}/>`
    case 'headphones':
      return `<path d="M50 122 Q48 34 120 34 Q192 34 190 122" fill="none" stroke="${ink}" stroke-width="12" stroke-linecap="round"/>
              <rect x="36" y="112" width="30" height="52" rx="13" fill="#0984E3" ${stroke}/>
              <rect x="174" y="112" width="30" height="52" rx="13" fill="#0984E3" ${stroke}/>`
    case 'bow':
      return `<path d="M120 52 Q86 30 78 60 Q86 76 120 60 Z" fill="#E84393" ${stroke}/>
              <path d="M120 52 Q154 30 162 60 Q154 76 120 60 Z" fill="#E84393" ${stroke}/>
              <circle cx="120" cy="56" r="11" fill="#FDCB6E" ${stroke}/>`
    case 'scarf':
      return `<path d="M70 178 Q120 200 170 178 L172 206 Q120 226 68 206 Z" fill="#E17055" ${stroke}/>
              <path d="M158 196 L182 236 L162 240 L142 202 Z" fill="#C25A3E" ${stroke}/>`
    case 'none':
    default:
      return ''
  }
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
/** 从 eye 分组之外的颜色选项里找与 rgb 最接近的 value */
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
 * 说明：纯前端无法真正"识别"五官，这里根据人像常见的区域位置取平均色：
 * 面部中央->肤色、头顶->发色、下方->衣服、四角->背景，再映射到最近的可选色。
 * 生成后可继续手动微调。
 * @param {File} file 图片文件
 * @returns {Promise<object>} 规范化后的 DIY 配置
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
          // 采样区域
          const skinRgb = avgRegion(data, W, H, 0.40, 0.48, 0.60, 0.66) // 面部中下
          const hairRgb = avgRegion(data, W, H, 0.34, 0.08, 0.66, 0.26) // 头顶
          const outfitRgb = avgRegion(data, W, H, 0.30, 0.78, 0.70, 0.96) // 下方衣服
          const bgRgb = [
            avgRegion(data, W, H, 0.02, 0.02, 0.16, 0.16),
            avgRegion(data, W, H, 0.84, 0.02, 0.98, 0.16),
            avgRegion(data, W, H, 0.02, 0.84, 0.16, 0.98),
            avgRegion(data, W, H, 0.84, 0.84, 0.98, 0.98)
          ]
          const bgAvg = [
            Math.round(bgRgb.reduce((s, c) => s + c[0], 0) / bgRgb.length),
            Math.round(bgRgb.reduce((s, c) => s + c[1], 0) / bgRgb.length),
            Math.round(bgRgb.reduce((s, c) => s + c[2], 0) / bgRgb.length)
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
            eyes: DEFAULT_DIY.eyes,
            expression: DEFAULT_DIY.expression,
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
