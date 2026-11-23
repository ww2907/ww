// ============================================================
// 验收脚本：下单统一到购物车（2026-11-23 需求）
// ------------------------------------------------------------
// 验证点：
//   1. 规格弹窗只有「加入购物车 / 立即结算」，两者写同一份购物车（不再有 buyNow 草稿）
//   2. 「立即结算」→ 跳 /order/:id，菜已在 localStorage 的 shiguang_cart 里
//   3. 同店可先加多个菜（含不同规格），再一次性结算
//   4. 提交只生成 1 张订单、带全部明细、金额等于结算页、提交后清空该店购物车
//   5. 首页「下单」：车里有菜 → 结算页；没菜 → 店铺页
//
// 跑法（Mock 模式，不碰数据库；服务与脚本必须写在同一条命令里，进程才不会被回收）：
//   cd shiguang-food-login
//   VITE_USE_MOCK=true VITE_ADMIN_USE_MOCK=true npx vite --host 127.0.0.1 --port 5199 &
//   node verify-cart-unified.mjs
//
// 依赖本机 Chrome；--no-sandbox / --no-proxy-server 是必须的（见 AI-CONTINUE.md §5.1）。
// ============================================================
import { spawn } from 'node:child_process'
import { writeFileSync, mkdtempSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const CHROME = 'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe'
const BASE = 'http://127.0.0.1:5199'
const PORT = 9333
const profile = mkdtempSync(join(tmpdir(), 'wbcdp-'))

const sleep = (ms) => new Promise((r) => setTimeout(r, ms))

const chrome = spawn(CHROME, [
  '--headless=new', '--no-sandbox', '--disable-gpu', '--no-proxy-server',
  `--remote-debugging-port=${PORT}`,
  `--user-data-dir=${profile}`,
  '--window-size=1280,1400',
  'about:blank'
], { stdio: 'ignore' })

let ws, id = 0
const pending = new Map()
const logs = []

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

// 写入登录态 / 购物车 / 地址后，强制整页加载到目标路由（改 query 才能触发真正的 reload）
async function seed({ cart = null, addr = null, to = '/#/home' } = {}) {
  await send('Page.navigate', { url: `${BASE}/?seed=${Date.now()}` })
  await sleep(1200)
  await evaluate(`(() => {
    const now = Date.now()
    localStorage.setItem('shiguang_session', JSON.stringify({
      account: 'demo', token: 'seed-token', loginAt: now, expireAt: now + 86400000, remember: false
    }))
    const cart = ${JSON.stringify(cart)}
    if (cart) localStorage.setItem('shiguang_cart', JSON.stringify(cart))
    else localStorage.removeItem('shiguang_cart')
    const addr = ${JSON.stringify(addr)}
    if (addr) localStorage.setItem('shiguang_addresses', JSON.stringify(addr))
    else localStorage.removeItem('shiguang_addresses')
    return true
  })()`)
  await send('Page.navigate', { url: `${BASE}/?r=${Date.now()}${to}` })
  await sleep(2400)
}

const results = []
const check = (name, ok, extra = '') => {
  results.push(`${ok ? 'PASS' : 'FAIL'}  ${name}${extra ? ' → ' + extra : ''}`)
}

const ADDR = [{
  id: 1, name: '张三', phone: '13800000000', tag: '家',
  province: '浙江省', city: '杭州市', detail: '西湖区测试路 1 号', isDefault: true
}]

try {
  ws = new WebSocket(await findWs())
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej })
  ws.onmessage = (ev) => {
    const msg = JSON.parse(ev.data)
    if (msg.id && pending.has(msg.id)) {
      const { resolve, reject } = pending.get(msg.id)
      pending.delete(msg.id)
      msg.error ? reject(new Error(JSON.stringify(msg.error))) : resolve(msg.result)
    }
    if (msg.method === 'Runtime.consoleAPICalled' && msg.params.type === 'error') {
      logs.push(msg.params.args.map((a) => a.value || a.description).join(' '))
    }
    if (msg.method === 'Runtime.exceptionThrown') {
      logs.push('EXCEPTION ' + (msg.params.exceptionDetails.exception?.description || ''))
    }
  }
  await send('Runtime.enable')
  await send('Page.enable')

  // ---- 1) 规格弹窗：两个按钮，都进购物车 ----
  await seed({ to: '/#/restaurant/1' })
  check('进店铺页', (await evaluate('location.hash')).startsWith('#/restaurant/1'), await evaluate('location.hash'))
  check('菜品有「选规格」入口', (await evaluate(`document.querySelector('.add-btn')?.textContent || ''`)).includes('选规格'))

  await evaluate(`document.querySelector('.add-btn').click(); true`)
  await sleep(500)
  const popup = await evaluate(`(() => {
    const add = document.querySelector('.dp-add')
    const buy = document.querySelector('.dp-buy')
    return { add: add ? add.textContent.trim() : null, buy: buy ? buy.textContent.trim() : null }
  })()`)
  check('弹窗「加入购物车」按钮', !!popup.add && popup.add.includes('加入购物车'), popup.add)
  check('弹窗「立即结算」按钮', !!popup.buy && popup.buy.includes('立即结算'), popup.buy)
  writeFileSync(join(tmpdir(), 'wb_popup.png'), Buffer.from((await send('Page.captureScreenshot', { format: 'png' })).data, 'base64'))

  // ---- 2) 立即结算 → /order/:id，且落进购物车而不是独立草稿 ----
  await evaluate(`document.querySelector('.dp-buy').click(); true`)
  await sleep(1300)
  check('立即结算 → 跳 /order/1', (await evaluate('location.hash')).startsWith('#/order/1'), await evaluate('location.hash'))
  const cartItems = await evaluate(`(() => {
    const c = JSON.parse(localStorage.getItem('shiguang_cart') || '{}')['1'] || { items: {} }
    return Object.values(c.items || {}).map((it) => it.name + '×' + it.qty)
  })()`)
  check('菜进了购物车（不是独立草稿）', cartItems.length > 0, cartItems.join(', '))
  check('没有生成 buyNow 草稿', (await evaluate(`localStorage.getItem('shiguang_buy_now')`)) === null)
  const page1 = await evaluate(`(() => ({
    title: document.querySelector('.top-title')?.textContent.trim(),
    hasAddMore: !!document.querySelector('.add-more'),
    warn: (document.querySelector('.cart-warn')?.textContent || '').trim(),
    disabled: document.querySelector('.cartbar .submit')?.disabled
  }))()`)
  check('结算页标题「购物车 · 结算」', page1.title === '购物车 · 结算', page1.title)
  check('结算页有「＋ 加点菜」', page1.hasAddMore)
  check('没地址时提交置灰并提示', page1.disabled === true && page1.warn.includes('收货地址'), page1.warn)
  writeFileSync(join(tmpdir(), 'wb_order.png'), Buffer.from((await send('Page.captureScreenshot', { format: 'png' })).data, 'base64'))

  // ---- 3) 首页「下单」两条分支 ----
  const recommended = [3, 12, 17, 21, 25, 32] // admin_config.recommend 的 6 家店
  const seedCart = {}
  for (const rid of recommended) {
    seedCart[rid] = {
      restaurantId: String(rid), restaurantName: '种子店',
      items: { 9001: { dishKey: '9001', id: 9001, name: '种子菜', price: 10, emoji: '🍜', desc: '', specText: '', qty: 1 } }
    }
  }
  const clickOrder = () => evaluate(`(() => {
    const b = [...document.querySelectorAll('.order-btn')].find((x) => x.textContent.trim() === '下单')
    if (!b) return false
    b.click(); return true
  })()`)

  await seed({ cart: seedCart, to: '/#/home' })
  check('首页卡片有「下单」', await clickOrder())
  await sleep(1300)
  const urlHasCart = await evaluate('location.hash')
  check('车里有菜 → 「下单」直接进结算页', /#\/order\/\d+$/.test(urlHasCart), urlHasCart)

  await seed({ to: '/#/home' })
  await clickOrder()
  await sleep(1300)
  const urlNoCart = await evaluate('location.hash')
  check('车里没菜 → 「下单」进店铺页挑菜', /#\/restaurant\/\d+$/.test(urlNoCart), urlNoCart)
  check('没有偷偷建空车', (await evaluate(`Object.keys(JSON.parse(localStorage.getItem('shiguang_cart') || '{}')).length`)) === 0)

  // ---- 4) 同店多菜 → 一次结算 → 一张订单 ----
  await seed({ addr: ADDR, to: '/#/restaurant/1' })
  await evaluate(`document.querySelectorAll('.add-btn')[0].click(); true`)
  await sleep(400)
  await evaluate(`document.querySelector('.dp-add').click(); true`)   // 菜 A ×1
  await sleep(500)
  await evaluate(`document.querySelectorAll('.add-btn')[1].click(); true`)
  await sleep(400)
  await evaluate(`document.querySelectorAll('.dp-step')[1].click(); document.querySelector('.dp-add').click(); true`) // 菜 B ×2
  await sleep(500)
  await evaluate(`(() => {                                                  // 菜 A 换个规格 ×1 → 独立一行
    document.querySelectorAll('.add-btn')[0].click()
    return true
  })()`)
  await sleep(400)
  await evaluate(`(() => {
    const opts = document.querySelectorAll('.dp-spec .dp-opt')
    if (opts.length > 1) opts[opts.length - 1].click()
    document.querySelector('.dp-add').click()
    return true
  })()`)
  await sleep(700)

  const multi = await evaluate(`(() => {
    const c = JSON.parse(localStorage.getItem('shiguang_cart') || '{}')['1'] || { items: {} }
    const rows = Object.values(c.items || {})
    return {
      rows: rows.length,
      qty: rows.reduce((s, it) => s + it.qty, 0),
      barCount: document.querySelector('.cartbar .cart-count')?.textContent.trim(),
      barTotal: document.querySelector('.cartbar .cart-total .amount')?.textContent.trim()
    }
  })()`)
  check('同店可加多个菜（3 行 / 4 份）', multi.rows === 3 && multi.qty === 4, `${multi.rows} 行 / ${multi.qty} 份`)
  check('底部购物车栏同步', (multi.barCount || '').includes('4'), multi.barCount)

  await evaluate(`document.querySelector('.cartbar .submit').click(); true`)
  await sleep(1500)
  const checkout = await evaluate(`(() => ({
    hash: location.hash,
    rows: document.querySelectorAll('.menu .dish').length,
    total: document.querySelector('.cart-total .amount')?.textContent.trim(),
    submitText: document.querySelector('.cartbar .submit')?.textContent.trim(),
    disabled: document.querySelector('.cartbar .submit')?.disabled
  }))()`)
  check('去结算 → /order/1', checkout.hash.startsWith('#/order/1'), checkout.hash)
  check('结算页 3 行明细都在', checkout.rows === 3, `${checkout.rows} 行`)
  check('结算金额与店铺页一致', checkout.total === multi.barTotal, `${checkout.total} vs ${multi.barTotal}`)
  check('按钮=提交并支付且可点', checkout.submitText === '提交并支付' && checkout.disabled === false, checkout.submitText)

  await evaluate(`localStorage.setItem('shiguang_mock_orders', '[]'); document.querySelector('.cartbar .submit').click(); true`)
  await sleep(2200)
  const submitted = await evaluate(`(() => {
    const orders = JSON.parse(localStorage.getItem('shiguang_mock_orders') || '[]')
    const o = orders[0] || null
    return {
      hash: location.hash,
      orderCount: orders.length,
      items: o ? (o.items || []).length : 0,
      amount: o ? o.totalAmount : null,
      cartLeft: Object.values(JSON.parse(localStorage.getItem('shiguang_cart') || '{}')['1']?.items || {}).length
    }
  })()`)
  check('只生成 1 张订单', submitted.orderCount === 1, `${submitted.orderCount} 张`)
  check('订单带全部 3 条明细', submitted.items === 3, `${submitted.items} 条明细`)
  check('订单金额=结算金额', `¥${Number(submitted.amount).toFixed(2)}` === multi.barTotal, `¥${submitted.amount} vs ${multi.barTotal}`)
  check('提交后清空该店购物车', submitted.cartLeft === 0)
  check('提交后跳「我的订单」', submitted.hash.startsWith('#/orders'), submitted.hash)

  check('控制台无报错', logs.length === 0, logs.slice(0, 3).join(' | '))
} catch (e) {
  results.push('ERROR ' + e.message)
} finally {
  const fail = results.filter((r) => !r.startsWith('PASS')).length
  console.log(results.join('\n'))
  console.log(`\n${results.length - fail}/${results.length} PASS`)
  try { ws && ws.close() } catch (e) { /* ignore */ }
  chrome.kill()
  process.exitCode = fail ? 1 : 0
}
