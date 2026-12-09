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

/**
 * 精确店铺映射（2026-12-09）：70 家店各有专属配图，按店名从免费图库挑最贴切的图，
 * 每家店一个独立 slug；图库里没有贴切图时再按名字生成新图（生成图直接覆盖同名 slug 即可）。
 * 顺序与数据库 restaurant.id 1~70 一致，slug 用拼音+品类，便于后续逐张替换。
 */
const SHOP_EXACT = [
  ['巷子口牛肉面', 'shop-xiangzikou-beef-noodle'],
  ['麦奇轻食沙拉', 'shop-maiqi-salad'],
  ['糖潮甜品铺', 'shop-tangchao-dessert'],
  ['拾光咖啡', 'shop-shiguang-coffee'],
  ['老成都火锅', 'shop-laochengdu-hotpot'],
  ['脆脆炸鸡铺', 'shop-cuicui-fried-chicken'],
  ['阿婆云吞面', 'shop-apo-wonton'],
  ['莓日茶研', 'shop-meiri-tea'],
  ['老街口面馆', 'shop-laojiekou-noodle'],
  ['小满面馆', 'shop-xiaoman-noodle'],
  ['见一面面馆', 'shop-jian-yimian-noodle'],
  ['煮意面馆', 'shop-zhuyi-noodle'],
  ['汤先生面馆', 'shop-tangxiansheng-noodle'],
  ['暖食面馆', 'shop-nuanshi-noodle'],
  ['晨光面馆', 'shop-chenguang-noodle'],
  ['巷尾面馆', 'shop-xiangwei-noodle'],
  ['面香居面馆', 'shop-mianxiangju-noodle'],
  ['北方味面馆', 'shop-beifangwei-noodle'],
  ['饱饱快餐', 'shop-baobao-fastfood'],
  ['大口快餐', 'shop-dakou-fastfood'],
  ['急急快餐', 'shop-jiji-fastfood'],
  ['饱嗝快餐', 'shop-baoge-fastfood'],
  ['快乐快餐', 'shop-kuaile-fastfood'],
  ['薯叔快餐', 'shop-shushu-fastfood'],
  ['炸物快餐', 'shop-zhawu-fastfood'],
  ['饱了快餐', 'shop-baole-fastfood'],
  ['嗨吃快餐', 'shop-haichi-fastfood'],
  ['速达快餐', 'shop-suda-fastfood'],
  ['汉堡侠快餐', 'shop-hanbaoxia-fastfood'],
  ['甜心甜品', 'shop-tianxin-dessert'],
  ['奶油甜品', 'shop-naiyou-dessert'],
  ['莓好甜品', 'shop-meihao-dessert'],
  ['半糖甜品', 'shop-bantang-dessert'],
  ['糯糯甜品', 'shop-nuonuo-dessert'],
  ['焙焙甜品', 'shop-beibei-dessert'],
  ['小甜甜品', 'shop-xiaotian-dessert'],
  ['糖罐甜品', 'shop-tangguan-dessert'],
  ['芋见甜品', 'shop-yujian-dessert'],
  ['暖糖甜品', 'shop-nuantang-dessert'],
  ['半杯茶饮', 'shop-banbei-tea'],
  ['柠夏茶饮', 'shop-ningxia-tea'],
  ['椰岛茶饮', 'shop-yedao-tea'],
  ['煮茶茶饮', 'shop-zhucha-tea'],
  ['鲜果茶饮', 'shop-xianguo-tea'],
  ['慢茶茶饮', 'shop-mancha-tea'],
  ['青柚茶饮', 'shop-qingyou-tea'],
  ['茶叔茶饮', 'shop-chashu-tea'],
  ['一杯茶饮', 'shop-yibei-tea'],
  ['柚见茶饮', 'shop-youjian-tea'],
  ['甘露茶饮', 'shop-ganlu-tea'],
  ['绿野轻食', 'shop-lvye-light'],
  ['轻氧轻食', 'shop-qingyang-light'],
  ['纤纤轻食', 'shop-xianxian-light'],
  ['每日轻食', 'shop-meiri-light'],
  ['鲜野轻食', 'shop-xianye-light'],
  ['素拾轻食', 'shop-sushi-light'],
  ['轻拌轻食', 'shop-qingban-light'],
  ['藜麦轻食', 'shop-limai-light'],
  ['元气轻食', 'shop-yuanqi-light'],
  ['青蔬轻食', 'shop-qingshu-light'],
  ['巴蜀火锅', 'shop-bashu-hotpot'],
  ['椒麻火锅', 'shop-jiaoma-hotpot'],
  ['渝味火锅', 'shop-yuwei-hotpot'],
  ['锅气火锅', 'shop-guoqi-hotpot'],
  ['辣府火锅', 'shop-lafu-hotpot'],
  ['红汤火锅', 'shop-hongtang-hotpot'],
  ['沸腾火锅', 'shop-feiteng-hotpot'],
  ['渝记火锅', 'shop-yuji-hotpot'],
  ['椒香火锅', 'shop-jiaoxiang-hotpot'],
  ['蜀大火锅', 'shop-shuda-hotpot']
]

/**
 * 精确菜品映射（2026-12-07）：85 种基础菜品各有专属配图，避免不同菜显示同一张图。
 * key 是去掉店铺前缀后的基础菜名，value 是 public/images 下的独立图片 slug。
 * 每道基础菜都有唯一 slug（即使内容复用图库，文件名也独立，便于后续逐张替换）。
 */
const DISH_EXACT = [
  ['招牌牛肉面', 'dish-beef-noodle'],
  ['红油抄手', 'dish-chili-wonton'],
  ['酸辣肥肠面', 'dish-beef-offal-noodle'],
  ['卤香豆干', 'dish-dried-tofu'],
  ['冰镇酸梅汤', 'dish-sour-plum-drink'],
  ['鸡胸蔬菜沙拉', 'dish-chicken-salad'],
  ['牛油果鸡蛋三明治', 'dish-avocado-sandwich'],
  ['藜麦时蔬碗', 'dish-quinoa-bowl'],
  ['烤时蔬卷', 'dish-veggie-wrap'],
  ['鲜榨羽衣甘蓝汁', 'dish-kale-juice'],
  ['现烤舒芙蕾', 'dish-souffle'],
  ['海盐提拉米苏', 'dish-tiramisu'],
  ['莓果千层', 'dish-mille-crepe'],
  ['焦糖布丁', 'dish-caramel-pudding'],
  ['芋泥啵啵杯', 'dish-taro-boba'],
  ['深烘手冲单品', 'dish-pour-over'],
  ['生椰拿铁', 'dish-coconut-latte'],
  ['桂花乌龙拿铁', 'dish-osmanthus-latte'],
  ['气泡美式', 'dish-americano'],
  ['脏脏可可', 'dish-dirty-cocoa'],
  ['麻辣牛油锅', 'dish-hotpot'],
  ['鲜切黄喉', 'dish-beef-aorta'],
  ['手打虾滑', 'dish-shrimp-paste'],
  ['现炸酥肉', 'dish-fried-pork'],
  ['红糖糍粑', 'dish-rice-cake'],
  ['韩式雪花炸鸡', 'dish-fried-chicken'],
  ['安格斯牛肉堡', 'dish-burger'],
  ['黄金薯条', 'dish-fries'],
  ['芝士薯泥', 'dish-mashed-potato'],
  ['蜂蜜芥末鸡块', 'dish-chicken-nugget'],
  ['鲜虾云吞面', 'dish-wonton-soup'],
  ['老北京炸酱面', 'dish-zhajiang-noodle'],
  ['鲜虾仁肠粉', 'dish-rice-roll'],
  ['艇仔粥', 'dish-congee'],
  ['萝卜牛杂', 'dish-beef-offal'],
  ['草莓啵啵鲜奶茶', 'dish-strawberry-milk-tea'],
  ['多肉葡萄', 'dish-grape-drink'],
  ['茉莉奶绿', 'dish-jasmine-milk-tea'],
  ['杨枝甘露', 'dish-mango-pomelo'],
  ['柠檬冷萃', 'dish-lemon-cold-brew'],
  ['番茄鸡蛋面', 'dish-tomato-egg-noodle'],
  ['红油拌面', 'dish-oil-noodle'],
  ['酸菜肉丝面', 'dish-pickled-noodle'],
  ['葱油拌面', 'dish-scallion-noodle'],
  ['红烧排骨面', 'dish-rib-noodle'],
  ['三鲜馄饨', 'dish-wonton'],
  ['炸酱面', 'dish-noodle-zhajiang'],
  ['担担面', 'dish-dandan-noodle'],
  ['阳春面', 'dish-yangchun-noodle'],
  ['油泼面', 'dish-oil-splashed-noodle'],
  ['雪菜肉丝面', 'dish-snow-veg-noodle'],
  ['小笼汤包', 'dish-xiaolongbao'],
  ['夏威夷披萨', 'dish-pizza'],
  ['鸡肉卷', 'dish-chicken-wrap'],
  ['香辣鸡翅', 'dish-chicken-wings'],
  ['照烧鸡腿饭', 'dish-chicken-rice'],
  ['冰镇可乐', 'dish-cola'],
  ['双层芝士堡', 'dish-double-burger'],
  ['墨西哥塔可', 'dish-taco'],
  ['盐酥鸡', 'dish-salt-crispy-chicken'],
  ['香草纸杯蛋糕', 'dish-cupcake'],
  ['爆浆甜甜圈', 'dish-donut'],
  ['黄油曲奇', 'dish-butter-cookie'],
  ['巧克力熔岩', 'dish-choco-lava'],
  ['苹果派', 'dish-apple-pie'],
  ['大福团子', 'dish-daifuku'],
  ['珍珠奶茶', 'dish-milk-tea'],
  ['鲜榨橙汁', 'dish-orange-juice'],
  ['桂花乌龙', 'dish-osmanthus-tea'],
  ['椰子水', 'dish-coconut-water'],
  ['黑糖波波', 'dish-brown-sugar-boba'],
  ['白桃乌龙', 'dish-peach-oolong'],
  ['三文鱼牛油果沙拉', 'dish-salmon-salad'],
  ['全麦照烧卷', 'dish-teriyaki-wrap'],
  ['南瓜浓汤', 'dish-pumpkin-soup'],
  ['鹰嘴豆沙拉', 'dish-chickpea-salad'],
  ['希腊酸奶杯', 'dish-greek-yogurt'],
  ['能量碗', 'dish-energy-bowl'],
  ['鲜切牛肉', 'dish-beef-slices'],
  ['鸭肠', 'dish-duck-intestine'],
  ['蔬菜拼盘', 'dish-veggie-platter'],
  ['手工豆皮', 'dish-tofu-skin'],
  ['鱼丸拼盘', 'dish-fishball-platter'],
  ['宽粉', 'dish-wide-vermicelli']
]

// 店铺名前缀（从菜名里剥掉，取到基础菜名）
const SHOP_PREFIXES = [
  '老街口', '小满', '见一面', '煮意', '汤先生', '暖食', '晨光', '巷尾', '面香居', '北方味',
  '饱饱', '大口', '急急', '饱嗝', '快乐', '薯叔', '炸物', '饱了', '嗨吃', '速达', '汉堡侠',
  '甜心', '奶油', '莓好', '半糖', '糯糯', '焙焙', '小甜', '糖罐', '芋见', '暖糖',
  '半杯', '柠夏', '椰岛', '煮茶', '鲜果', '慢茶', '青柚', '茶叔', '一杯', '柚见', '甘露',
  '绿野', '轻氧', '纤纤', '每日', '鲜野', '素拾', '轻拌', '藜麦', '元气', '青蔬',
  '巴蜀', '椒麻', '渝味', '锅气', '辣府', '红汤', '沸腾', '渝记', '椒香', '蜀大'
]

function stripShopPrefix(name) {
  const s = String(name || '').trim()
  for (const p of SHOP_PREFIXES) {
    if (s.startsWith(p)) return s.slice(p.length)
  }
  return s
}

function exactDishPhoto(text) {
  // 直接用完整名称匹配
  const direct = DISH_EXACT.find(([name]) => name === text)
  if (direct) return photo(direct[1])
  // 去掉店铺前缀后再匹配
  const base = stripShopPrefix(text)
  const hit = DISH_EXACT.find(([name]) => name === base)
  return hit ? photo(hit[1]) : ''
}

function exactShopPhoto(text) {
  const hit = SHOP_EXACT.find(([name]) => name === text)
  return hit ? photo(hit[1]) : ''
}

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
  // 精确映射优先：店铺 70 家 / 菜品 85 种基础菜各有专属图
  if (kind === 'shop') {
    const exact = exactShopPhoto(s)
    if (exact) return exact
  } else {
    const exact = exactDishPhoto(s)
    if (exact) return exact
  }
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

  // 菜品：优先用菜名做精确匹配（避免 cat/desc 拼接干扰）
  if (kind === 'dish') {
    const dishName = item.dishName || item.name || ''
    if (dishName) {
      const exact = exactDishPhoto(dishName)
      if (exact) return exact
    }
  }

  // 店铺：优先用店名做精确匹配（避免 cat/desc 拼接干扰）
  if (kind === 'shop') {
    const shopName = item.restaurantName || item.shopName || item.name || ''
    if (shopName) {
      const exact = exactShopPhoto(String(shopName).trim())
      if (exact) return exact
    }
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
