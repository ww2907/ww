// ============================================================
// 验收脚本：后台「店铺起送价管理」（2026-11-23 需求）
// ------------------------------------------------------------
// A 段 · 真实后端（Vite 5199，.env 里 VITE_USE_MOCK=false）
//   1. 用 www / admin123 登录后台，进入 /admin/restaurant
//   2. 列表渲染 70 家店、每行都能编辑起送价 / 配送费
//   3. 改「巷子口牛肉面」起送价 25 → 33.5、配送费 0 → 2，保存后：
//      - 接口回的是新值（真正写进 restaurant 表，不是只改内存）
//      - 底部「最近起送价调整」出现一条 ¥25.00 → ¥33.50
//   4. 再改回 25 / 0，确认能恢复（脚本不改变你库里的最终数据）
//
// B 段 · Mock（Vite 5198，VITE_USE_MOCK=true）
//   5. 结算页会拦起送价：合计 ¥12、起送 ¥25 → 按钮禁用且提示「还差 ¥13.00 起送」
//   6. 把起送价覆盖成 ¥10（模拟后台改成 10）→ 按钮恢复可点
//
// 跑法（两条服务 + 脚本必须在同一条命令里，否则进程会被回收）：
//   node verify-min-order.mjs
// ============================================================
import { spawn } from 'node:child_process'
import { writeFileSync, mkdtempSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const CHROME = 'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe'
const REAL = 'http://127.0.0.1:5199'
const MOCK = 'http://127.0.0.1:5198'
const PORT = 9334
const profile = mkdtempSync(join(tmpdir(), 'wbcdp-'))

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))
let pass = 0
let fail = 0
function check(name, ok, extra = '') {
  if (ok) { pass++; console.log('PASS  ' + name + (extra ? '  → ' + extra : '')) }
  else { fail++; console.log('FAIL  ' + name + (extra ? '  → ' + extra : '')) }
}

const chrome = spawn(CHROME, [
  '--headless=new', '--no-sandbox', '--disable-gpu', '--no-proxy-server',
  `--remote-debugging-port=${PORT}`,
  `--user-data-dir=${profile}`,
  '--window-size=1360,1500',
  'about:blank'
], { stdio: 'ignore' })

let ws, id = 0
const pending = new Map()

async function findWs() {
  for (let i = 0; i < 40; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json()
      const page = list.find((t) => t.type === 'page')
      if (page && page.webSocketDebuggerUrl) return page.webSocketDebuggerUrl
    } catch (e) { /* 还没起来 */ }
    await sleep(250)
  }
  throw new Error('CDP 未就绪')
}

function send(method, params = {}) {
  const mid = ++id
  ws.send(JSON.stringify({ id: mid, method, params }))
  return new Promise((resolve, reject) => pending.set(mid, { resolve, reject }))
}

async function evaluate(expr) {
  const r = await send('Runtime.evaluate', { expression: expr, returnByValue: true, awaitPromise: true })
  if (r.exceptionDetails) throw new Error('页面异常: ' + JSON.stringify(r.exceptionDetails.exception))
  return r.result.value
}

async function waitFor(expr, timeout = 15000) {
  const t0 = Date.now()
  while (Date.now() - t0 < timeout) {
    try { if (await evaluate(expr)) return true } catch (e) { /* 页面还没挂载 */ }
    await sleep(300)
  }
  return false
}

// Vue 受控输入：必须走原生 setter + input 事件，直接赋 value 不会触发 v-model
const SET_VAL = `(el, v) => {
  const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set
  setter.call(el, String(v))
  el.dispatchEvent(new Event('input', { bubbles: true }))
  el.dispatchEvent(new Event('change', { bubbles: true }))
}`

async function main() {
  ws = new WebSocket(await findWs())
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej })
  ws.onmessage = (ev) => {
    const msg = JSON.parse(ev.data)
    if (msg.id && pending.has(msg.id)) {
      const p = pending.get(msg.id); pending.delete(msg.id)
      if (msg.error) p.reject(new Error(msg.error.message)); else p.resolve(msg.result)
    }
  }
  await send('Page.enable')
  await send('Runtime.enable')

  // ================= A 段：真实后端 =================
  await send('Page.navigate', { url: `${REAL}/#/admin-login` })
  await sleep(1800)
  const hasLogin = await waitFor(`!!document.querySelector('input[type=password]')`)
  check('A1 后台登录页可打开', hasLogin)

  await evaluate(`(() => {
    const el = document.querySelector('input[type=password]')
    ;(${SET_VAL})(el, 'admin123')
    document.querySelector('button[type=submit]').click()
    return true
  })()`)
  const logged = await waitFor(`location.hash.indexOf('#/admin/') === 0 && location.hash !== '#/admin-login'`, 15000)
  check('A2 www/admin123 登录成功', logged, await evaluate('location.hash'))

  await send('Page.navigate', { url: `${REAL}/#/admin/restaurant` })
  await sleep(2200)
  const pageInfo = await evaluate(`(() => {
    const rows = [...document.querySelectorAll('.rows .row:not(.head)')]
    return {
      hash: location.hash,
      title: document.querySelector('.page-head h1')?.textContent.trim() || '',
      rowCount: rows.length,
      moneyInputs: rows.filter(r => r.querySelectorAll('.money input').length === 2).length,
      kpis: [...document.querySelectorAll('.kpi .num')].map(e => e.textContent.trim()),
      firstShop: rows[0]?.querySelector('.shop-text strong')?.textContent.trim() || ''
    }
  })()`)
  check('A3 路由进到起送价管理页', pageInfo.hash === '#/admin/restaurant', pageInfo.hash)
  check('A4 标题正确', pageInfo.title.includes('店铺起送价管理'), pageInfo.title)
  check('A5 70 家店铺全部列出', pageInfo.rowCount === 70, pageInfo.rowCount + ' 行')
  check('A6 每行都有起送价 / 配送费输入框', pageInfo.moneyInputs === pageInfo.rowCount, pageInfo.moneyInputs + ' 行')
  check('A7 顶部概览有数据', pageInfo.kpis.length === 4, pageInfo.kpis.join(' / '))

  // 改第一家店：25 / 0 → 33.5 / 2
  // 注意：v-model 的更新和 .save 按钮的渲染都在 nextTick，必须分两步，中间等一拍
  const found = await evaluate(`(() => {
    const row = [...document.querySelectorAll('.rows .row:not(.head)')]
      .find(r => (r.querySelector('.shop-text strong')?.textContent || '').includes('巷子口牛肉面'))
    if (!row) return { ok: false, msg: '没找到巷子口牛肉面' }
    const ins = row.querySelectorAll('.money input')
    ;(${SET_VAL})(ins[0], 33.5)
    ;(${SET_VAL})(ins[1], 2)
    return { ok: true }
  })()`)
  check('A8a 行内输入已填写', found.ok, JSON.stringify(found))
  await sleep(500)
  const edited = await evaluate(`(() => {
    const row = [...document.querySelectorAll('.rows .row:not(.head)')]
      .find(r => (r.querySelector('.shop-text strong')?.textContent || '').includes('巷子口牛肉面'))
    const dirty = row.classList.contains('dirty')
    const save = row.querySelector('.save')
    if (save) save.click()
    return { ok: true, dirty, hasSave: !!save }
  })()`)
  check('A8 改动后行变为「待保存」且出现保存按钮', edited.dirty && edited.hasSave, JSON.stringify(edited))
  await sleep(2200)

  const toast = await evaluate(`document.querySelector('.toast')?.textContent.trim() || ''`)
  check('A9 保存后有成功提示', toast.includes('33.50'), toast)

  const apiRow = await evaluate(`(async () => {
    const r = await (await fetch('/api/admin/restaurant')).json()
    const hit = (r.data || []).find(x => x.id === 1)
    return hit
  })()`)
  check('A10 数据库真的改了起送价', apiRow && Number(apiRow.minOrder) === 33.5, JSON.stringify(apiRow))
  check('A11 数据库真的改了配送费', apiRow && Number(apiRow.deliveryFee) === 2, JSON.stringify(apiRow))

  const logText = await evaluate(`(() => {
    const l = document.querySelector('.logrow:not(.head)')
    return l ? l.textContent.replace(/\\s+/g, ' ').trim() : ''
  })()`)
  check('A12 调整记录出现新流水', logText.includes('33.50') && logText.includes('www'), logText)

  await sleep(300)
  const shot = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true })
  writeFileSync('C:/Users/Administrator/AppData/Local/Temp/wb_min_order.png', Buffer.from(shot.data, 'base64'))
  check('A13 截图已保存', true, 'wb_min_order.png')

  // 改回原值
  await evaluate(`(() => {
    const row = [...document.querySelectorAll('.rows .row:not(.head)')]
      .find(r => (r.querySelector('.shop-text strong')?.textContent || '').includes('巷子口牛肉面'))
    const ins = row.querySelectorAll('.money input')
    ;(${SET_VAL})(ins[0], 25)
    ;(${SET_VAL})(ins[1], 0)
    return true
  })()`)
  await sleep(500)
  await evaluate(`(() => {
    const row = [...document.querySelectorAll('.rows .row:not(.head)')]
      .find(r => (r.querySelector('.shop-text strong')?.textContent || '').includes('巷子口牛肉面'))
    row.querySelector('.save')?.click()
    return true
  })()`)
  await sleep(2200)
  const restored = await evaluate(`(async () => {
    const r = await (await fetch('/api/admin/restaurant')).json()
    const hit = (r.data || []).find(x => x.id === 1)
    return hit
  })()`)
  check('A14 改回 25 / 0 生效（验证可恢复）',
    restored && Number(restored.minOrder) === 25 && Number(restored.deliveryFee) === 0,
    JSON.stringify(restored))

  // ================= B 段：Mock 结算页起送拦截 =================
  await send('Page.navigate', { url: `${MOCK}/?seed=${Date.now()}` })
  await sleep(1500)
  await evaluate(`(() => {
    const now = Date.now()
    localStorage.setItem('shiguang_session', JSON.stringify({
      account: 'demo', token: 'mock-token', loginAt: now, expireAt: now + 86400000, remember: false
    }))
    localStorage.setItem('shiguang_cart', JSON.stringify({
      '1': {
        restaurantId: '1',
        restaurantName: '巷子口牛肉面',
        items: {
          '999': { dishKey: '999', id: 999, name: '测试小菜', price: 12, qty: 1, emoji: '🥢', specText: '' }
        }
      }
    }))
    localStorage.setItem('shiguang_addresses', JSON.stringify([
      { id: 'addr_1', name: '演示用户', phone: '13800000000', tag: '家', province: '广东省', city: '深圳市', detail: '科技园南路 8 号', isDefault: true }
    ]))
    localStorage.removeItem('shiguang_shop_delivery')
    return true
  })()`)

  await send('Page.navigate', { url: `${MOCK}/#/order/1` })
  await sleep(2200)
  const gate = await evaluate(`(() => {
    const btn = document.querySelector('.cartbar .submit')
    return {
      hash: location.hash,
      disabled: btn ? btn.disabled : null,
      label: btn ? btn.textContent.replace(/\\s+/g, ' ').trim() : '',
      warn: document.querySelector('.cart-total .cart-warn')?.textContent.trim() || '',
      total: document.querySelector('.cart-total .amount')?.textContent.trim() || ''
    }
  })()`)
  check('B1 合计低于起送价时按钮禁用', gate.disabled === true, JSON.stringify(gate))
  check('B2 按钮文案显示还差多少起送', gate.label.includes('还差') && gate.label.includes('13.00'), gate.label)
  check('B3 底部给出差额提示', gate.warn.includes('起送'), gate.warn)

  // 模拟后台把起送价改成 10
  await evaluate(`(() => {
    localStorage.setItem('shiguang_shop_delivery', JSON.stringify({ '1': { minOrder: 10 } }))
    return true
  })()`)
  await send('Page.reload')
  await sleep(2200)
  const after = await evaluate(`(() => {
    const btn = document.querySelector('.cartbar .submit')
    return {
      disabled: btn ? btn.disabled : null,
      label: btn ? btn.textContent.replace(/\\s+/g, ' ').trim() : '',
      storeSub: document.querySelector('.store-sub')?.textContent.replace(/\\s+/g, ' ').trim() || ''
    }
  })()`)
  check('B4 起送价降到 10 后按钮可点', after.disabled === false, JSON.stringify(after))
  check('B5 按钮恢复「提交并支付」', after.label.includes('提交并支付'), after.label)
  check('B6 店铺信息行显示新的起送价', after.storeSub.includes('起送 ¥10.00'), after.storeSub)

  // ================= C 段：合并结算（多店）的起送预检 =================
  // 一店一单循环提交，如果不先整体检查，会出现「前几家已下单、后面那家失败」的半成功状态。
  await send('Page.navigate', { url: `${MOCK}/?seed=${Date.now()}` })
  await sleep(1200)
  await evaluate(`(() => {
    const now = Date.now()
    localStorage.setItem('shiguang_session', JSON.stringify({
      account: 'demo', token: 'mock-token', loginAt: now, expireAt: now + 86400000, remember: false
    }))
    // 店 1 合计 ¥12（起送 25，不够）；店 2 合计 ¥60（起送 30，够）
    localStorage.setItem('shiguang_cart', JSON.stringify({
      '1': { restaurantId: '1', restaurantName: '巷子口牛肉面',
             items: { '901': { dishKey: '901', id: 901, name: '小菜A', price: 12, qty: 1, emoji: '🥢', specText: '' } } },
      '2': { restaurantId: '2', restaurantName: '麦奇轻食沙拉',
             items: { '902': { dishKey: '902', id: 902, name: '沙拉B', price: 60, qty: 1, emoji: '🥗', specText: '' } } }
    }))
    localStorage.setItem('shiguang_addresses', JSON.stringify([
      { id: 'addr_1', name: '演示用户', phone: '13800000000', tag: '家', province: '广东省', city: '深圳市', detail: '科技园南路 8 号', isDefault: true }
    ]))
    localStorage.removeItem('shiguang_shop_delivery')
    localStorage.removeItem('shiguang_mock_orders')
    return true
  })()`)
  await send('Page.navigate', { url: `${MOCK}/#/checkout-all` })
  await sleep(2200)

  const groupsInfo = await evaluate(`document.querySelectorAll('.block .menu').length`)
  check('C1 合并结算页列出 2 家店', groupsInfo === 2, groupsInfo + ' 组')

  await evaluate(`document.querySelector('.cartbar .submit')?.click(); true`)
  await sleep(1500)
  const blocked = await evaluate(`(() => {
    const cart = JSON.parse(localStorage.getItem('shiguang_cart') || '{}')
    const orders = JSON.parse(localStorage.getItem('shiguang_mock_orders') || '[]')
    return {
      toast: document.querySelector('.toast-host .t-msg')?.textContent.trim() || '',
      btn: (() => { const b = document.querySelector('.cartbar .submit'); return b ? { disabled: b.disabled, label: b.textContent.replace(/\s+/g, ' ').trim() } : null })(),
      stores: Object.keys(cart).length,
      orders: orders.length
    }
  })()`)
  check('C2a 提交按钮可点（地址已就绪）', blocked.btn && blocked.btn.disabled === false, JSON.stringify(blocked.btn))
  check('C2 有店铺不足起送时整体拦下（提示含店名+差额）',
    blocked.toast.includes('没到起送价') && blocked.toast.includes('巷子口牛肉面') && blocked.toast.includes('13.00'),
    blocked.toast)
  check('C3 被拦后购物车没被清空', blocked.stores === 2, blocked.stores + ' 家店')
  check('C4 被拦后没有生成任何订单', blocked.orders === 0, blocked.orders + ' 单')

  console.log('\n===== 汇总：' + pass + ' PASS / ' + fail + ' FAIL =====')
  chrome.kill()
  process.exit(fail ? 1 : 0)
}

main().catch((e) => {
  console.error('脚本异常:', e.message)
  chrome.kill()
  process.exit(1)
})
