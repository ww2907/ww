import { mockFallbackEnabled, authHeaders } from './authHeaders.js'

// ============================================================
// 后台管理系统 - 接口层
// ------------------------------------------------------------
// 与 auth.js / food.js 保持同一套契约：
//   - VITE_USE_MOCK 默认 true（无需后端即可演示）
//   - 真实后端路由统一挂在 /api/admin 下
//   - 返回结构约定：{ code: 0, data: {...}, message: 'ok' }
// ============================================================
import { adminData, setAdminSession, persistAdminData, clearAdminSession, canEnterAdmin, ADMIN_PRIMARY_ACCOUNT } from '../store/admin.js'
import { MOCK_RESTAURANTS, enrichRestaurant } from './food.js'

// 后台是否使用本地模拟：由独立的 VITE_ADMIN_USE_MOCK 控制，
// 这样可在「用户登录仍走 mock」的前提下，单独把后台管理切到真实后端。
export const ADMIN_USE_MOCK = mockFallbackEnabled(import.meta.env.VITE_ADMIN_USE_MOCK)
export const ADMIN_API_BASE = import.meta.env.VITE_API_BASE || '/api'

export const ADMIN_ENDPOINTS = {
  login: '/admin/login',
  nav: '/admin/nav',
  search: '/admin/search',
  recommend: '/admin/recommend',
  category: '/admin/category',
  dish: '/admin/dish',
  restaurantOptions: '/admin/restaurant/options',
  restaurant: '/admin/restaurant',
  minOrderLogs: '/admin/restaurant/min-order-logs',
  upload: '/admin/upload',
  stats: '/admin/stats',
  user: '/admin/user',
  order: '/admin/order',
  chat: '/admin/chat'
}

// 后台 mock 不预置固定口令；真实登录由服务端校验
const mockAdmins = new Map()

function delay(ms) { return new Promise((r) => setTimeout(r, ms)) }
function clone(v) { return JSON.parse(JSON.stringify(v)) }

// 真实后端请求
async function httpReq(method, path, payload, params) {
  const { createHttpClient } = await import('./httpClient.js')
  const http = await createHttpClient(ADMIN_API_BASE, true)
  let res
  try {
    res = await http.request({ method, url: path, data: payload, params })
  } catch (e) {
    // 把 axios 的 "Network Error" 翻译成能直接照着排查的提示
    if (!e.response) {
      const origin = typeof location !== 'undefined' ? location.origin : ''
      const viaLocalhost = /localhost|127\.0\.0\.1/.test(origin)
      throw new Error(
        '无法连接后端服务（' + (ADMIN_API_BASE + path) + '）' +
        (viaLocalhost
          ? '：当前页面是通过 ' + origin + ' 打开的，请改用本机 IP 地址重新打开页面后再登录。'
          : '：请确认后端已在 8081 端口启动，然后刷新页面重试。')
      )
    }
    throw new Error(e.response.data?.message || e.message || '请求失败')
  }
  if (res.data.code !== 0) throw new Error(res.data.message || '请求失败')
  return res.data.data
}

// ============ 登录（仅登录，无注册）============
export async function adminLogin({ account, password, captchaId, captchaCode }) {
  const acc = String(account || '').trim()
  if (!canEnterAdmin(acc)) {
    throw new Error('该账号无后台管理权限，仅 ' + ADMIN_PRIMARY_ACCOUNT + ' 可进入后台')
  }
  if (ADMIN_USE_MOCK) {
    await delay(600)
    if (!password) throw new Error('请输入密码')
    if (mockAdmins.get(acc) !== password) throw new Error('账号或密码错误')
    const token = 'admin-token-' + Date.now()
    setAdminSession(acc, token)
    return { token, account: acc }
  }
  const payload = { account: acc, password }
  // 生产环境后端强制校验；dev 收到 undefined 字段会被忽略。
  if (captchaId) payload.captchaId = captchaId
  if (captchaCode) payload.captchaCode = captchaCode
  const data = await httpReq('post', ADMIN_ENDPOINTS.login, payload)
  setAdminSession(data.account, data.token, data.expiresIn)
  return data
}

export async function adminLogout() {
  if (!ADMIN_USE_MOCK) {
    try {
      const { createHttpClient } = await import('./httpClient.js')
      const http = await createHttpClient(ADMIN_API_BASE, true)
      await http.post('/auth/logout', {})
    } catch (e) {
      // 服务端登出失败也要清本地令牌，不能让用户卡在前台。
      console.warn('[admin] 服务端登出失败，已清理本地会话：', e.message)
    }
  }
  clearAdminSession()
}

// ============ 1. 导航配置（顶部 + 底部）============
export async function getNavConfig() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return { top: clone(adminData.navTop), bottom: clone(adminData.navBottom) }
  }
  return httpReq('get', ADMIN_ENDPOINTS.nav)
}
export async function updateNavConfig({ top, bottom }) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    adminData.navTop = top
    adminData.navBottom = bottom
    persistAdminData()
    return { ok: true }
  }
  return httpReq('put', ADMIN_ENDPOINTS.nav, { top, bottom })
}

// ============ 2. 搜索配置 ============
export async function getSearchConfig() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return clone(adminData.search)
  }
  return httpReq('get', ADMIN_ENDPOINTS.search)
}
export async function updateSearchConfig(config) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    adminData.search = config
    persistAdminData()
    return { ok: true }
  }
  return httpReq('put', ADMIN_ENDPOINTS.search, config)
}

// ============ 3. 推荐美食 ============
export async function getRecommend() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return { ids: clone(adminData.recommendedIds) }
  }
  return httpReq('get', ADMIN_ENDPOINTS.recommend)
}
export async function updateRecommend(ids) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    adminData.recommendedIds = ids
    persistAdminData()
    return { ok: true }
  }
  return httpReq('put', ADMIN_ENDPOINTS.recommend, { ids })
}

// ============ 4. 分类 ============
export async function listCategories() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return clone(adminData.categories)
  }
  return httpReq('get', ADMIN_ENDPOINTS.category)
}
export async function saveCategory(cat) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    if (cat.id) {
      const i = adminData.categories.findIndex((c) => c.id === cat.id)
      if (i >= 0) adminData.categories[i] = { ...adminData.categories[i], ...cat }
    } else {
      const id = Math.max(0, ...adminData.categories.map((c) => c.id)) + 1
      adminData.categories.push({ id, parentId: 0, sortOrder: adminData.categories.length + 1, ...cat })
    }
    persistAdminData()
    return { ok: true }
  }
  return httpReq(cat.id ? 'put' : 'post', ADMIN_ENDPOINTS.category, cat)
}
export async function removeCategory(id) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    adminData.categories = adminData.categories.filter((c) => c.id !== id)
    persistAdminData()
    return { ok: true }
  }
  return httpReq('delete', ADMIN_ENDPOINTS.category + '/' + id)
}

// ============ 4. 菜品（真实 dish 表，按店铺隔离）============
/**
 * 店铺下拉：GET /admin/restaurant/options → [{id,name}]
 * 后台「菜品管理 / 价格管理」都先选一家店（每家约 5 道菜，一屏放得下），
 * 这样后台改的就是前台菜单同一张 dish 表，改价/上下架能立刻生效。
 */
export async function listRestaurantOptions() {
  if (ADMIN_USE_MOCK) {
    await delay(80)
    const list = (adminData.restaurants || []).map((r) => ({ id: r.id, name: r.name }))
    // mock 数据里没有店铺维度，给一个占位选项，避免下拉框空着
    return list.length ? list : [{ id: 0, name: '演示店铺（mock）' }]
  }
  return httpReq('get', ADMIN_ENDPOINTS.restaurantOptions)
}

/** 某店菜品：GET /admin/dish?restaurantId=1（不传则后端默认取第一家店） */
export async function listDishes(restaurantId) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    const list = clone(adminData.dishes)
    if (!restaurantId) return list
    // 严格按店铺过滤：删空一家店的菜后应显示空列表，而不是回退成"全店菜品"。
    // mock 的兜底菜品没有 restaurantId，统一归到占位店铺（id=0）。
    return list.filter((d) => Number(d.restaurantId || 0) === Number(restaurantId || 0))
  }
  return httpReq('get', ADMIN_ENDPOINTS.dish, null, restaurantId ? { restaurantId } : undefined)
}
export async function saveDish(dish) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    if (dish.id) {
      const i = adminData.dishes.findIndex((d) => d.id === dish.id)
      if (i >= 0) adminData.dishes[i] = { ...adminData.dishes[i], ...dish }
    } else {
      const id = Math.max(0, ...adminData.dishes.map((d) => d.id)) + 1
      adminData.dishes.push({ id, sort: adminData.dishes.length + 1, enabled: true, ...dish })
    }
    persistAdminData()
    return { ok: true }
  }
  return httpReq(dish.id ? 'put' : 'post', ADMIN_ENDPOINTS.dish, dish)
}
export async function removeDish(id) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    adminData.dishes = adminData.dishes.filter((d) => d.id !== id)
    persistAdminData()
    return { ok: true }
  }
  return httpReq('delete', ADMIN_ENDPOINTS.dish + '/' + id)
}

// ============ 4.1 店铺起送价（后台「起送价管理」）============
// 真实模式写的是 restaurant.min_order / delivery_fee —— 与前台店铺页、结算页读的是同一份数据；
// mock 模式写到 localStorage 的 shiguang_shop_delivery，api/food.js 会读同一份覆盖值，
// 所以演示时后台改完，首页「起送 ¥x」也会跟着变。
const MOCK_DELIVERY_KEY = 'shiguang_shop_delivery'
const MOCK_DELIVERY_LOG_KEY = 'shiguang_shop_delivery_logs'

function readDeliveryMap() {
  try { return JSON.parse(localStorage.getItem(MOCK_DELIVERY_KEY) || '{}') || {} } catch (e) { return {} }
}
function writeDeliveryMap(m) {
  try { localStorage.setItem(MOCK_DELIVERY_KEY, JSON.stringify(m)) } catch (e) { /* ignore */ }
}
function readDeliveryLogs() {
  try { return JSON.parse(localStorage.getItem(MOCK_DELIVERY_LOG_KEY) || '[]') || [] } catch (e) { return [] }
}
function writeDeliveryLogs(list) {
  try { localStorage.setItem(MOCK_DELIVERY_LOG_KEY, JSON.stringify(list.slice(0, 50))) } catch (e) { /* ignore */ }
}

// mock 模式下店铺的可写副本：首次读取时用 MOCK_RESTAURANTS 播种，
// 之后的新增 / 改名 / 换图 / 删除都写这份 localStorage，刷新不丢。
const MOCK_RESTAURANT_DB_KEY = 'shiguang_admin_restaurants'

function seedMockRestaurants() {
  const ov = readDeliveryMap()
  return MOCK_RESTAURANTS.map((r) => {
    const x = enrichRestaurant(r)
    const o = ov[r.id] || {}
    return {
      id: r.id,
      name: r.name,
      emoji: r.emoji || '',
      image: r.image || '',
      cat: r.cat || '',
      categoryId: r.categoryId || 0,
      desc: r.desc || '',
      tags: r.tags || '',
      sort: r.sort || 0,
      rating: x.rating,
      distance: x.distance,
      minOrder: o.minOrder != null ? o.minOrder : x.minOrder,
      deliveryFee: o.deliveryFee != null ? o.deliveryFee : x.deliveryFee,
      eta: o.eta != null && o.eta !== '' ? o.eta : x.eta,
      openStatus: o.openStatus != null ? o.openStatus : x.openStatus
    }
  })
}

function readMockRestaurantDb() {
  try {
    const raw = localStorage.getItem(MOCK_RESTAURANT_DB_KEY)
    if (raw) {
      const list = JSON.parse(raw)
      if (Array.isArray(list)) return list
    }
  } catch (e) { /* ignore */ }
  const seeded = seedMockRestaurants()
  writeMockRestaurantDb(seeded)
  return seeded
}

function writeMockRestaurantDb(list) {
  try { localStorage.setItem(MOCK_RESTAURANT_DB_KEY, JSON.stringify(list)) } catch (e) { /* ignore */ }
}

/** 店铺列表（含店名 / 门头图 / 分类 / 简介 / 起送价 / 营业状态）：GET /admin/restaurant */
export async function listAdminRestaurants() {
  if (!ADMIN_USE_MOCK) return httpReq('get', ADMIN_ENDPOINTS.restaurant)
  await delay(150)
  return clone(readMockRestaurantDb())
}

/**
 * 新增 / 编辑店铺：POST | PUT /admin/restaurant
 * @param {object} payload { id?, name, image?, emoji?, cat?, categoryId?, desc?, tags?, sort?, rating?, distance?, minOrder?, deliveryFee?, eta?, openStatus? }
 */
export async function saveRestaurant(payload) {
  if (!ADMIN_USE_MOCK) {
    return httpReq(payload && payload.id ? 'put' : 'post', ADMIN_ENDPOINTS.restaurant, payload)
  }
  await delay(180)
  const name = String(payload?.name || '').trim()
  if (!name) throw new Error('店铺名称不能为空')
  const list = readMockRestaurantDb()
  if (payload.id) {
    const i = list.findIndex((r) => Number(r.id) === Number(payload.id))
    if (i < 0) throw new Error('店铺不存在')
    list[i] = { ...list[i], ...payload, name }
    writeMockRestaurantDb(list)
    return { id: list[i].id, name }
  }
  const id = Math.max(0, ...list.map((r) => Number(r.id) || 0)) + 1
  const row = {
    id, name, emoji: '', image: '', cat: '', categoryId: 0, desc: '', tags: '',
    sort: 0, rating: 4.5, distance: '', minOrder: 20, deliveryFee: 0,
    eta: '30分钟', openStatus: 1, ...payload
  }
  list.push(row)
  writeMockRestaurantDb(list)
  return { id, name }
}

/** 删除店铺（连带店内菜品）：DELETE /admin/restaurant/{id} */
export async function removeRestaurant(id) {
  if (!ADMIN_USE_MOCK) return httpReq('delete', ADMIN_ENDPOINTS.restaurant + '/' + id)
  await delay(150)
  const list = readMockRestaurantDb()
  const hit = list.find((r) => Number(r.id) === Number(id))
  if (!hit) throw new Error('店铺不存在')
  writeMockRestaurantDb(list.filter((r) => Number(r.id) !== Number(id)))
  adminData.dishes = adminData.dishes.filter((d) => Number(d.restaurantId) !== Number(id))
  persistAdminData()
  return { id: Number(id), name: hit.name }
}

/**
 * 上传图片：POST /admin/upload（multipart: file + kind）
 * @param {File} file 图片文件
 * @param {'dish'|'shop'} kind 用于文件名前缀，便于运维区分
 * @returns {Promise<{url: string}>} 同源地址，直接写进 dish.image / restaurant.image
 */
export async function uploadImage(file, kind = 'dish') {
  if (!file) throw new Error('请选择图片')
  if (ADMIN_USE_MOCK) {
    // mock 模式没有后端落盘，转成 data URL 演示（utils/images.js 允许 data:image/*）
    await delay(250)
    const url = await new Promise((resolve, reject) => {
      const reader = new FileReader()
      reader.onload = () => resolve(String(reader.result || ''))
      reader.onerror = () => reject(new Error('读取图片失败'))
      reader.readAsDataURL(file)
    })
    if (!url) throw new Error('读取图片失败')
    return { url }
  }

  // 上传要带 multipart，不能沿用默认的 application/json，这里单独建一个实例
  const { default: axios } = await import('axios')
  const form = new FormData()
  form.append('file', file)
  form.append('kind', kind)
  let res
  try {
    res = await axios.post(ADMIN_API_BASE + ADMIN_ENDPOINTS.upload, form, {
      timeout: 30000,
      headers: authHeaders(true)
    })
  } catch (e) {
    throw new Error(e.response?.data?.message || e.message || '图片上传失败')
  }
  if (!res.data || res.data.code !== 0) {
    throw new Error(res.data?.message || '图片上传失败')
  }
  return res.data.data || {}
}

/** 改起送价 / 配送费：PUT /admin/restaurant/{id}/delivery  body: { minOrder, deliveryFee, eta?, openStatus?, operator? } */
export async function updateRestaurantDelivery(id, payload) {
  if (!ADMIN_USE_MOCK) {
    return httpReq('put', ADMIN_ENDPOINTS.restaurant + '/' + id + '/delivery', payload)
  }
  await delay(180)
  const all = await listAdminRestaurants()
  const cur = all.find((x) => Number(x.id) === Number(id))
  if (!cur) throw new Error('店铺不存在')

  const minOrder = round2(payload.minOrder)
  const deliveryFee = payload.deliveryFee != null ? round2(payload.deliveryFee) : Number(cur.deliveryFee)
  if (!Number.isFinite(minOrder) || minOrder < 0 || minOrder > 999) throw new Error('起送价需在 0 ~ 999 元之间')
  if (!Number.isFinite(deliveryFee) || deliveryFee < 0 || deliveryFee > 99) throw new Error('配送费需在 0 ~ 99 元之间')

  const eta = payload.eta != null ? String(payload.eta).trim() : cur.eta
  const openStatus = payload.openStatus != null ? Number(payload.openStatus) : Number(cur.openStatus)

  const ov = readDeliveryMap()
  ov[id] = { minOrder, deliveryFee, eta, openStatus }
  writeDeliveryMap(ov)

  // 同步写店铺副本，避免下次列表读到旧的起送价（前台 mock 仍读 shiguang_shop_delivery）
  const db = readMockRestaurantDb()
  const di = db.findIndex((r) => Number(r.id) === Number(id))
  if (di >= 0) {
    db[di] = { ...db[di], minOrder, deliveryFee, eta, openStatus }
    writeMockRestaurantDb(db)
  }

  if (Number(cur.minOrder) !== minOrder || Number(cur.deliveryFee) !== deliveryFee) {
    const logs = readDeliveryLogs()
    const d = new Date()
    const pad = (n) => String(n).padStart(2, '0')
    logs.unshift({
      id: d.getTime(),
      restaurantId: Number(id),
      restaurantName: cur.name,
      oldMinOrder: Number(cur.minOrder),
      newMinOrder: minOrder,
      oldDeliveryFee: Number(cur.deliveryFee),
      newDeliveryFee: deliveryFee,
      operator: payload.operator || 'admin',
      createdAt: `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
    })
    writeDeliveryLogs(logs)
  }

  return { id: Number(id), name: cur.name, minOrder, deliveryFee, eta, openStatus, logged: true }
}

/** 最近调整记录：GET /admin/restaurant/min-order-logs?limit=20 */
export async function listMinOrderLogs(limit = 20) {
  if (!ADMIN_USE_MOCK) return httpReq('get', ADMIN_ENDPOINTS.minOrderLogs, null, { limit })
  await delay(80)
  return readDeliveryLogs().slice(0, limit)
}

// ============ 8. 数字管理 · 经营数据看板 ============
// mock 看板数据：结构与后端 GET /api/admin/stats 一致
const mockDashboard = {
  overview: {
    orderTotal: 27, gmv: 1286.5, userTotal: 14, dishTotal: 10,
    dishOnSale: 10, categoryTotal: 7, todayOrder: 3, todayGmv: 142.0
  },
  categoryDist: [
    { categoryId: 2, categoryName: '面食', dishCount: 2, sumPrice: 50.0 },
    { categoryId: 3, categoryName: '快餐', dishCount: 2, sumPrice: 64.0 },
    { categoryId: 4, categoryName: '甜点', dishCount: 1, sumPrice: 32.0 },
    { categoryId: 5, categoryName: '饮品', dishCount: 2, sumPrice: 50.0 },
    { categoryId: 6, categoryName: '轻食', dishCount: 2, sumPrice: 56.0 },
    { categoryId: 7, categoryName: '火锅', dishCount: 1, sumPrice: 58.0 }
  ],
  priceDist: [
    { priceRange: '0-15', dishCount: 0 }, { priceRange: '15-25', dishCount: 4 },
    { priceRange: '25-35', dishCount: 5 }, { priceRange: '35-50', dishCount: 0 },
    { priceRange: '50+', dishCount: 1 }
  ],
  orderTrend: (() => {
    const arr = []
    const base = new Date('2026-11-02')
    for (let i = 13; i >= 0; i--) {
      const d = new Date(base); d.setDate(base.getDate() - i)
      const cnt = [1, 0, 2, 3, 1, 2, 4, 2, 1, 3, 2, 1, 2, 3][13 - i] || 0
      arr.push({ date: d.toISOString().slice(0, 10), count: cnt, gmv: Math.round(cnt * 45 * 100) / 100 })
    }
    return arr
  })(),
  topDishes: [
    { dishName: '招牌牛肉面', qty: 12, amount: 336.0 },
    { dishName: '生椰拿铁', qty: 9, amount: 198.0 },
    { dishName: '麻辣牛油锅', qty: 7, amount: 406.0 },
    { dishName: '现烤舒芙蕾', qty: 6, amount: 192.0 },
    { dishName: '鸡胸蔬菜沙拉', qty: 5, amount: 130.0 }
  ]
}

/** 数字管理看板聚合指标：GET /admin/stats */
export async function getDashboard() {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    return clone(mockDashboard)
  }
  return httpReq('get', ADMIN_ENDPOINTS.stats)
}

// ============ 7. 价格（数字管理）============
/** 单条改价：PUT /admin/dish/{id}/price  body: { price } */
export async function updateDishPrice(id, price) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    const d = adminData.dishes.find((x) => x.id === id)
    if (d) d.price = round2(price)
    persistAdminData()
    return { ok: true }
  }
  return httpReq('put', ADMIN_ENDPOINTS.dish + '/' + id + '/price', { price })
}

/** 批量改价：POST /admin/dish/price/batch  body: { mode, value, ids } */
export async function batchUpdatePrice({ mode, value, ids }) {
  if (ADMIN_USE_MOCK) {
    await delay(250)
    const set = new Set(ids)
    adminData.dishes.forEach((d) => {
      if (!set.has(d.id)) return
      let p = Number(d.price) || 0
      if (mode === 'rate') p = p * Number(value)
      else if (mode === 'add') p = p + Number(value)
      else p = Number(value)
      if (p < 0) p = 0
      d.price = round2(p)
    })
    persistAdminData()
    return { ok: true, count: ids.length }
  }
  return httpReq('post', ADMIN_ENDPOINTS.dish + '/price/batch', { mode, value, ids })
}

function round2(v) {
  const n = Number(v)
  if (!isFinite(n)) return 0
  return Math.round(n * 100) / 100
}

// ============ 5. 用户 ============
export async function listUsers() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return clone(adminData.users)
  }
  return httpReq('get', ADMIN_ENDPOINTS.user)
}
export async function updateUser(user) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    const i = adminData.users.findIndex((u) => u.id === user.id)
    if (i >= 0) adminData.users[i] = { ...adminData.users[i], ...user }
    persistAdminData()
    return { ok: true }
  }
  return httpReq('put', ADMIN_ENDPOINTS.user, user)
}
export async function removeUser(id) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    adminData.users = adminData.users.filter((u) => u.id !== id)
    persistAdminData()
    return { ok: true }
  }
  return httpReq('delete', ADMIN_ENDPOINTS.user + '/' + id)
}

// 用户收货地址（后台只读查看 + 删除脏数据），对应前台「我的 → 收货地址管理」
// mock 数据仅用于演示，按 userId 分组
const mockUserAddresses = {
  1: [
    { id: 11, account: 'demo', name: '林小满', phone: '13800001234', tag: '家', province: '广东省', city: '深圳市', detail: '南山区科技园南路 8 号 1203', isDefault: true },
    { id: 12, account: 'demo', name: '林小满', phone: '13800001234', tag: '公司', province: '广东省', city: '深圳市', detail: '福田区深南大道 1000 号 A 座 22F', isDefault: false }
  ],
  2: [
    { id: 21, account: 'xiaoming', name: '王小明', phone: '13900002345', tag: '学校', province: '浙江省', city: '杭州市', detail: '西湖区余杭塘路 866 号 5 号楼', isDefault: true }
  ],
  3: [],
  4: []
}

/** 查看某位用户的收货地址：GET /admin/user/{id}/address */
export async function listUserAddresses(userId) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return clone(mockUserAddresses[userId] || [])
  }
  return httpReq('get', ADMIN_ENDPOINTS.user + '/' + userId + '/address')
}

/** 删除某位用户的收货地址：DELETE /admin/user/{id}/address/{addressId} */
export async function removeUserAddress(userId, addressId) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    mockUserAddresses[userId] = (mockUserAddresses[userId] || []).filter((a) => a.id !== addressId)
    return { ok: true }
  }
  return httpReq('delete', ADMIN_ENDPOINTS.user + '/' + userId + '/address/' + addressId)
}

// ============ 6. 订单 ============
export async function listOrders() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return clone(adminData.orders)
  }
  return httpReq('get', ADMIN_ENDPOINTS.order)
}
export async function updateOrderStatus(id, status) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    const i = adminData.orders.findIndex((o) => o.id === id)
    if (i >= 0) adminData.orders[i].status = status
    persistAdminData()
    return { ok: true }
  }
  return httpReq('put', ADMIN_ENDPOINTS.order + '/' + id + '/status', { status })
}

// ============ 7. 客服消息（用户 ↔ 商家）============
// 聊天必须有真实会话与两侧消息，mock 模式下没有可联动的数据，返回空列表让页面正常渲染空态。
export async function listChatConversations() {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return []
  }
  return httpReq('get', ADMIN_ENDPOINTS.chat + '/conversations')
}

export async function listChatMessages(conversationId) {
  if (ADMIN_USE_MOCK) {
    await delay(150)
    return []
  }
  return httpReq('get', ADMIN_ENDPOINTS.chat + '/conversations/' + conversationId + '/messages')
}

export async function sendChatReply(conversationId, content) {
  if (ADMIN_USE_MOCK) {
    await delay(200)
    return { id: Date.now(), conversationId, senderType: 'merchant', content, createdAt: '' }
  }
  return httpReq('post', ADMIN_ENDPOINTS.chat + '/conversations/' + conversationId + '/messages', { content })
}
