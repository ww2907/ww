<script setup>
import { ref, reactive, computed, onMounted, onUnmounted, watch } from 'vue'
import { listCategories, listDishes, updateDishPrice, batchUpdatePrice, getDashboard, listRestaurantOptions } from '../../api/admin.js'
import { dishImage } from '../../utils/images.js'

const categories = ref([])
const dishes = ref([])
const restaurants = ref([])   // 菜品按店铺隔离，先选店再看价
const storeId = ref(0)
const loading = ref(false)

// 数字管理看板数据
const stats = ref(null)
const statsLoading = ref(false)

const overview = computed(() => stats.value?.overview || {})
const categoryDist = computed(() => stats.value?.categoryDist || [])
const priceDist = computed(() => stats.value?.priceDist || [])
const orderTrend = computed(() => stats.value?.orderTrend || [])
const topDishes = computed(() => stats.value?.topDishes || [])

// 图表缩放基准
const catMax = computed(() => Math.max(1, ...categoryDist.value.map((c) => Number(c.dishCount) || 0)))
const priceMax = computed(() => Math.max(1, ...priceDist.value.map((p) => Number(p.dishCount) || 0)))
const topMax = computed(() => Math.max(1, ...topDishes.value.map((d) => Number(d.qty) || 0)))

// 订单趋势 SVG（柱=营业额，折线=订单数）
const TW = 680, TH = 210, TL = 40, TR = 14, TT = 18, TB = 26
const plotW = TW - TL - TR
const plotH = TH - TT - TB
const trendGmvMax = computed(() => Math.max(1, ...orderTrend.value.map((t) => Number(t.gmv) || 0)))
const trendCntMax = computed(() => Math.max(1, ...orderTrend.value.map((t) => Number(t.count) || 0)))
const trendBars = computed(() => {
  const n = orderTrend.value.length || 1
  const step = plotW / n
  return orderTrend.value.map((t, i) => {
    const h = (Number(t.gmv) || 0) / trendGmvMax.value * plotH
    return { x: TL + i * step + step * 0.18, w: step * 0.64, h, gmv: t.gmv }
  })
})
const trendLine = computed(() => {
  const n = orderTrend.value.length || 1
  const step = plotW / n
  return orderTrend.value.map((t, i) => {
    const x = TL + (i + 0.5) * step
    const y = TT + plotH - (Number(t.count) || 0) / trendCntMax.value * plotH
    return x.toFixed(1) + ',' + y.toFixed(1)
  }).join(' ')
})
const trendLabels = computed(() => {
  const n = orderTrend.value.length || 1
  const step = plotW / n
  const out = []
  orderTrend.value.forEach((t, i) => {
    if (n > 10 && i % 2 !== 0 && i !== n - 1) return
    out.push({ x: TL + (i + 0.5) * step, label: String(t.date).slice(5) })
  })
  return out
})

function money(v) { return '¥' + (Number(v) || 0).toFixed(2) }

// ---------- 价格调整（原有功能）----------
// 批量工具条
const batchMode = ref('rate')      // rate 百分比 | add 加减 | set 统一定价
const batchValue = ref(1)
const step = ref(0.5)
const steps = [0.5, 1, 5]

const toastMsg = ref('')
const toastShow = ref(false)
let toastTimer = null
function showToast(msg) {
  toastMsg.value = msg; toastShow.value = true
  clearTimeout(toastTimer)
  toastTimer = setTimeout(() => (toastShow.value = false), 2200)
}

const catName = computed(() => {
  const m = {}
  categories.value.forEach((c) => (m[c.id] = c.name))
  return m
})

// 概览统计
const avgPrice = computed(() => {
  if (!dishes.value.length) return '0.00'
  const sum = dishes.value.reduce((s, d) => s + (Number(d.price) || 0), 0)
  return (sum / dishes.value.length).toFixed(2)
})
const totalPrice = computed(() => {
  const sum = dishes.value.reduce((s, d) => s + (Number(d.price) || 0), 0)
  return sum.toFixed(2)
})

// 选择
const selectAll = computed({
  get: () => dishes.value.length > 0 && dishes.value.every((d) => d.selected),
  set: (v) => dishes.value.forEach((d) => (d.selected = v))
})
const selectedIds = computed(() => dishes.value.filter((d) => d.selected).map((d) => d.id))

const batchHint = computed(() => {
  const v = Number(batchValue.value)
  if (batchMode.value === 'rate') return `所选菜品价格将乘以 ${isFinite(v) ? v : '?'}（如 1.1 = +10%，0.9 = −10%）`
  if (batchMode.value === 'add') return `所选菜品价格在现价基础上 ${v >= 0 ? '加' : '减'} ${Math.abs(isFinite(v) ? v : 0)} 元`
  return `所选菜品价格统一设定为 ${isFinite(v) ? v : '?'} 元`
})

function fmt(p) {
  return Number(p || 0).toFixed(2)
}

function dirty(d) {
  return Number(d.editPrice) !== Number(d.price)
}

function bump(d, delta) {
  const cur = Number(d.editPrice)
  if (!isFinite(cur)) d.editPrice = 0
  else d.editPrice = Math.round((cur + delta) * 100) / 100
}

async function savePrice(d) {
  const v = Number(d.editPrice)
  if (!isFinite(v) || v < 0) {
    showToast('价格必须是 ≥ 0 的数字')
    d.editPrice = d.price
    return
  }
  try {
    await updateDishPrice(d.id, v)
    d.price = Math.round(v * 100) / 100
    showToast('已保存：' + d.name + ' ¥' + fmt(d.price))
  } catch (e) {
    showToast(e.message || '保存失败')
  }
}

async function applyBatch() {
  if (!selectedIds.value.length) { showToast('请先勾选要调整的菜品'); return }
  const payload = { mode: batchMode.value, value: Number(batchValue.value), ids: selectedIds.value }
  try {
    const res = await batchUpdatePrice(payload)
    const cnt = res && res.count != null ? res.count : selectedIds.value.length
    showToast('批量调整完成，影响 ' + cnt + ' 个菜品')
    await load() // 重新拉取最新价格
  } catch (e) {
    showToast(e.message || '批量调整失败')
  }
}

async function loadStats() {
  statsLoading.value = true
  try {
    stats.value = await getDashboard()
  } catch (e) {
    showToast(e.message || '看板数据加载失败')
  } finally {
    statsLoading.value = false
  }
}

async function load() {
  loading.value = true
  try {
    const [c, r] = await Promise.all([listCategories(), listRestaurantOptions()])
    categories.value = c
    restaurants.value = r
    storeId.value = r.length ? r[0].id : 0
    const d = await listDishes(storeId.value)
    dishes.value = d.map((x) => ({ ...x, editPrice: x.price, selected: false }))
  } catch (e) {
    showToast(e.message || '加载失败')
  } finally {
    loading.value = false
  }
}

// 换店铺 → 重新加载该店菜品与价格
watch(storeId, async (id) => {
  if (!id) return
  loading.value = true
  try {
    const d = await listDishes(id)
    dishes.value = d.map((x) => ({ ...x, editPrice: x.price, selected: false }))
  } catch (e) {
    showToast(e.message || '加载失败')
  } finally {
    loading.value = false
  }
})

onMounted(() => { loadStats(); load() })
onUnmounted(() => clearTimeout(toastTimer))
</script>

<template>
  <div class="page">
    <div class="page-head">
      <div>
        <h1>📊 数字管理 · 经营数据看板</h1>
        <p>实时汇总全平台经营数字：订单、营业额、用户、菜品与近期趋势。下方仍可逐条 / 批量调整菜品价格，改动实时写入数据库。</p>
      </div>
    </div>

    <div v-if="statsLoading && !stats" class="state"><span class="spinner"></span> 看板数据加载中…</div>

    <div v-else-if="stats" class="stack">
      <!-- KPI 卡片 -->
      <section class="kpis">
        <div class="kpi"><span class="num">{{ overview.orderTotal }}</span><span class="lab">累计订单</span></div>
        <div class="kpi"><span class="num">{{ money(overview.gmv) }}</span><span class="lab">营业额 (GMV)</span></div>
        <div class="kpi"><span class="num">{{ overview.userTotal }}</span><span class="lab">注册用户</span></div>
        <div class="kpi"><span class="num">{{ overview.dishTotal }}</span><span class="lab">菜品总数</span></div>
        <div class="kpi"><span class="num">{{ overview.dishOnSale }}</span><span class="lab">在售菜品</span></div>
        <div class="kpi"><span class="num">{{ overview.categoryTotal }}</span><span class="lab">菜品分类</span></div>
        <div class="kpi accent"><span class="num">{{ overview.todayOrder }}</span><span class="lab">今日订单</span></div>
        <div class="kpi accent"><span class="num">{{ money(overview.todayGmv) }}</span><span class="lab">今日营业额</span></div>
      </section>

      <!-- 图表区 -->
      <div class="charts">
        <!-- 分类菜品分布 -->
        <section class="card">
          <h2>🍱 分类菜品分布</h2>
          <div class="bars">
            <div class="barrow" v-for="c in categoryDist" :key="c.categoryId">
              <span class="bl">{{ c.categoryName }}</span>
              <div class="btrack"><div class="bfill" :style="{ width: (Number(c.dishCount) / catMax * 100) + '%' }"></div></div>
              <span class="bv">{{ c.dishCount }} 道 · {{ money(c.sumPrice) }}</span>
            </div>
          </div>
        </section>

        <!-- 价格区间分布 -->
        <section class="card">
          <h2>💰 价格区间分布</h2>
          <div class="bars">
            <div class="barrow" v-for="p in priceDist" :key="p.priceRange">
              <span class="bl">{{ p.priceRange }} 元</span>
              <div class="btrack"><div class="bfill alt" :style="{ width: (Number(p.dishCount) / priceMax * 100) + '%' }"></div></div>
              <span class="bv">{{ p.dishCount }} 道</span>
            </div>
          </div>
        </section>

        <!-- 订单趋势 -->
        <section class="card wide">
          <div class="card-head">
            <h2>📈 近 14 天订单趋势</h2>
            <div class="legend">
              <span><i class="lg bar"></i> 营业额</span>
              <span><i class="lg line"></i> 订单数</span>
            </div>
          </div>
          <svg class="trend" :viewBox="'0 0 ' + TW + ' ' + TH" preserveAspectRatio="none">
            <line :x1="TL" :y1="TT + plotH" :x2="TW - TR" :y2="TT + plotH" class="axis" />
            <rect v-for="(b, i) in trendBars" :key="'b' + i" :x="b.x" :y="TT + plotH - b.h" :width="b.w" :height="b.h" class="bar" rx="2" />
            <polyline :points="trendLine" class="pline" fill="none" />
            <template v-for="(b, i) in trendBars" :key="'c' + i">
              <circle :cx="TL + (i + 0.5) * (plotW / trendBars.length)" :cy="TT + plotH - (Number(orderTrend[i].count) || 0) / trendCntMax * plotH" r="2.6" class="pdot" />
            </template>
            <text v-for="(l, i) in trendLabels" :key="'t' + i" :x="l.x" :y="TH - 8" class="tlabel" text-anchor="middle">{{ l.label }}</text>
          </svg>
        </section>

        <!-- 热销菜品 -->
        <section class="card wide">
          <h2>🔥 热销菜品 Top5</h2>
          <div class="bars">
            <div class="barrow" v-for="(d, i) in topDishes" :key="d.dishName">
              <span class="bl"><b class="rank">{{ i + 1 }}</b> {{ d.dishName }}</span>
              <div class="btrack"><div class="bfill hot" :style="{ width: (Number(d.qty) / topMax * 100) + '%' }"></div></div>
              <span class="bv">{{ d.qty }} 份 · {{ money(d.amount) }}</span>
            </div>
          </div>
        </section>
      </div>

      <!-- 价格调整（原有功能）-->
      <div class="divider"><span>价格调整</span></div>

      <div v-if="loading" class="state"><span class="spinner"></span> 加载中…</div>

      <div v-else class="stack">
        <!-- 概览 -->
        <section class="stats">
          <div class="stat"><span class="num">{{ dishes.length }}</span><span class="lab">菜品总数</span></div>
          <div class="stat"><span class="num">¥{{ avgPrice }}</span><span class="lab">平均价格</span></div>
          <div class="stat"><span class="num">¥{{ totalPrice }}</span><span class="lab">价格合计</span></div>
        </section>

        <!-- 批量工具条 -->
        <section class="card tool">
          <label class="chk"><input type="checkbox" v-model="selectAll" /> 全选</label>
          <div class="field">
            <label>方式</label>
            <select v-model="batchMode">
              <option value="rate">百分比系数（×）</option>
              <option value="add">加减金额（±）</option>
              <option value="set">统一定价（=）</option>
            </select>
          </div>
          <div class="field">
            <label>数值</label>
            <input class="val" type="number" step="0.1" v-model.number="batchValue" />
          </div>
          <button class="apply" :disabled="!selectedIds.length" @click="applyBatch">
            批量应用（{{ selectedIds.length }}）
          </button>
          <span class="hint">{{ batchHint }}</span>
        </section>

        <!-- 明细列表 -->
        <section class="card">
          <div class="card-head">
            <h2>🍜 菜品价格明细（{{ dishes.length }}）</h2>
            <div class="steps">
              <label class="store-pick">
                <span>店铺</span>
                <select v-model.number="storeId">
                  <option v-for="r in restaurants" :key="r.id" :value="r.id">{{ r.name }}</option>
                </select>
              </label>
              <span>步进</span>
              <button v-for="s in steps" :key="s" :class="{ on: step === s }" @click="step = s">{{ s }}</button>
            </div>
          </div>
          <div class="rows">
            <div class="row head">
              <span class="c-sel"></span>
              <span class="c-emoji"></span>
              <span class="c-name">菜品</span>
              <span class="c-price">价格调整</span>
              <span class="c-act"></span>
            </div>
            <div class="row" v-for="d in dishes" :key="d.id">
              <span class="c-sel"><input type="checkbox" v-model="d.selected" /></span>
              <img class="c-emoji" :src="dishImage(d)" :alt="d.name" loading="lazy" />
              <span class="c-name">
                <strong>{{ d.name }}</strong>
                <small>{{ catName[d.categoryId] || '未分类' }}</small>
              </span>
              <span class="c-price">
                <div class="editor">
                  <button class="step-btn" @click="bump(d, -step)">−</button>
                  <input type="number" step="0.1" v-model.number="d.editPrice" @keyup.enter="savePrice(d)" />
                  <button class="step-btn" @click="bump(d, step)">+</button>
                  <span class="cur" :class="{ chg: dirty(d) }">¥{{ fmt(d.price) }}</span>
                </div>
              </span>
              <span class="c-act">
                <button class="save" v-if="dirty(d)" @click="savePrice(d)">保存</button>
                <span v-else class="saved">已同步</span>
              </span>
            </div>
          </div>
        </section>
      </div>
    </div>

    <div class="toast" :class="{ show: toastShow }">{{ toastMsg }}</div>
  </div>
</template>

<style scoped>
.page { max-width: 1000px; animation: adIn 0.4s ease both; }
.page-head h1 { font-size: 22px; font-weight: 900; color: #3d4a28; position: relative; padding-left: 14px; }
.page-head h1::before { content: ""; position: absolute; left: 0; top: 4px; bottom: 4px; width: 5px; border-radius: 4px; background: linear-gradient(180deg, #86ac3e, #a6c85f); }
.page-head p { margin-top: 6px; font-size: 13px; color: #8b956c; line-height: 1.6; }
.state { text-align: center; padding: 40px; color: #8b956c; }
.stack { display: flex; flex-direction: column; gap: 18px; }

/* KPI */
.kpis { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 14px; }
.kpi { background: linear-gradient(135deg, #3f4a2c, #38421f); color: #fff; border-radius: 16px; padding: 16px 18px; display: flex; flex-direction: column; gap: 4px; }
.kpi .num { font-size: 22px; font-weight: 900; }
.kpi .lab { font-size: 12px; color: #c3d98f; }
.kpi.accent { background: linear-gradient(135deg, #86ac3e, #a6c85f); }
.kpi.accent .lab { color: rgba(255,255,255,0.9); }

/* 图表区 */
.charts { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
.card { background: #fff; border-radius: 20px; padding: 18px; box-shadow: 0 10px 30px rgba(63,74,44,0.08); border: 1px solid #eff1de; transition: box-shadow 0.2s, transform 0.2s; }
.card:hover { box-shadow: 0 14px 36px rgba(63,74,44,0.12); transform: translateY(-2px); }
.card.wide { grid-column: 1 / -1; }
.card h2 { font-size: 15px; font-weight: 800; color: #3d4a28; margin-bottom: 14px; }
.card-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; flex-wrap: wrap; gap: 8px; }
.card-head h2 { margin-bottom: 0; }

.bars { display: flex; flex-direction: column; gap: 10px; }
.barrow { display: grid; grid-template-columns: 92px 1fr auto; align-items: center; gap: 10px; font-size: 13px; }
.barrow .bl { color: #3d4a28; font-weight: 700; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.barrow .bl .rank { display: inline-grid; place-items: center; width: 18px; height: 18px; border-radius: 6px; background: linear-gradient(135deg,#86ac3e,#a6c85f); color: #fff; font-size: 11px; margin-right: 4px; }
.btrack { height: 12px; background: #eef5f3; border-radius: 8px; overflow: hidden; }
.bfill { height: 100%; border-radius: 8px; background: linear-gradient(90deg, #86ac3e, #a6c85f); transition: width 0.4s; }
.bfill.alt { background: linear-gradient(90deg, #4a9bd4, #6fc3f0); }
.bfill.hot { background: linear-gradient(90deg, #ff9a3c, #ff6f61); }
.bv { color: #8b956c; font-weight: 700; white-space: nowrap; }

.legend { display: flex; gap: 14px; font-size: 12px; color: #8b956c; }
.legend span { display: flex; align-items: center; gap: 5px; }
.legend .lg { width: 12px; height: 12px; border-radius: 3px; display: inline-block; }
.legend .lg.bar { background: rgba(166,200,95,0.45); }
.legend .lg.line { width: 14px; height: 3px; border-radius: 2px; background: #ff6f61; }

.trend { width: 100%; height: auto; }
.trend .axis { stroke: #e6ead3; stroke-width: 1; }
.trend .bar { fill: rgba(166,200,95,0.38); }
.trend .pline { stroke: #ff6f61; stroke-width: 2; stroke-linejoin: round; }
.trend .pdot { fill: #ff6f61; }
.trend .tlabel { fill: #9aa482; font-size: 9px; }

.divider { display: flex; align-items: center; gap: 12px; color: #3d4a28; font-weight: 800; font-size: 15px; margin-top: 4px; }
.divider::before, .divider::after { content: ""; flex: 1; height: 1px; background: #ebeedb; }

/* 概览 */
.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 14px; }
.stat { background: linear-gradient(135deg, #3f4a2c, #38421f); color: #fff; border-radius: 16px; padding: 16px 18px; display: flex; flex-direction: column; gap: 4px; }
.stat .num { font-size: 24px; font-weight: 900; }
.stat .lab { font-size: 12px; color: #c3d98f; }

/* 批量工具条 */
.tool { display: flex; align-items: center; flex-wrap: wrap; gap: 14px; }
.tool .chk { display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; color: #3d4a28; cursor: pointer; }
.tool .field { display: flex; align-items: center; gap: 8px; font-size: 13px; color: #465; }
.tool .field label { font-weight: 700; color: #3d4a28; }
.tool select, .tool .val { padding: 9px 10px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 13px; background: #f7f9ec; }
.tool .val { width: 110px; }
.tool select:focus, .tool .val:focus { border-color: #a6c85f; outline: none; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); }
.tool .apply { border: none; background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; border-radius: 10px; padding: 10px 18px; font-weight: 800; font-size: 13px; cursor: pointer; box-shadow: 0 8px 18px rgba(105,125,55,0.3); }
.tool .apply:disabled { opacity: 0.45; cursor: not-allowed; box-shadow: none; }
.tool .hint { font-size: 12px; color: #8b956c; flex: 1; min-width: 160px; }

/* 步进选择 */
.steps { display: flex; align-items: center; gap: 6px; font-size: 12px; color: #8b956c; }
.steps button { border: 1.5px solid #e6ead3; background: #f7f9ec; color: #3d4a28; border-radius: 8px; padding: 5px 10px; font-weight: 700; cursor: pointer; }
.steps button.on { border-color: #a6c85f; background: #f1f5e2; color: #7ba239; }
.store-pick { display: flex; align-items: center; gap: 6px; font-size: 12px; font-weight: 700; color: #8b956c; }
.store-pick select { padding: 5px 8px; border: 1.5px solid #e6ead3; border-radius: 8px; background: #f7f9ec; font-size: 12px; max-width: 190px; }

/* 明细行 */
.rows { display: flex; flex-direction: column; gap: 8px; }
.row { display: grid; grid-template-columns: 34px 44px 1fr 300px 70px; align-items: center; gap: 10px; }
.row.head { font-size: 11px; color: #9aa482; font-weight: 700; padding: 0 4px; }
.row:not(.head):hover { background: #f7faee; border-radius: 12px; }
.c-name { display: flex; flex-direction: column; line-height: 1.3; min-width: 0; }
.c-name strong { font-size: 14px; font-weight: 800; color: #3d4a28; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.c-name small { font-size: 11px; color: #9aa482; }
.c-sel, .c-emoji { display: flex; justify-content: center; }
.c-emoji { width: 38px; height: 30px; object-fit: cover; border-radius: 8px; }
.c-sel input { width: 18px; height: 18px; accent-color: #86ac3e; cursor: pointer; }

.editor { display: flex; align-items: center; gap: 6px; }
.step-btn { width: 30px; height: 34px; border: 1.5px solid #e6ead3; background: #f7f9ec; color: #3d4a28; border-radius: 9px; font-size: 18px; font-weight: 800; cursor: pointer; flex: none; }
.step-btn:hover { background: #f1f5e2; border-color: #a6c85f; }
.editor input { width: 92px; padding: 8px 9px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 14px; font-weight: 700; background: #f7f9ec; text-align: right; }
.editor input:focus { border-color: #a6c85f; outline: none; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); }
.cur { font-size: 13px; font-weight: 800; color: #3d4a28; white-space: nowrap; }
.cur.chg { color: #86ac3e; }
.c-act { display: flex; justify-content: center; }
.save { border: none; background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; border-radius: 8px; padding: 8px 12px; font-size: 12px; font-weight: 800; cursor: pointer; box-shadow: 0 6px 14px rgba(105,125,55,0.3); }
.saved { font-size: 12px; color: #8cb152; }

.toast { position: fixed; top: 28px; left: 50%; transform: translateX(-50%) translateY(-20px) scale(0.95); background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; padding: 13px 24px; border-radius: 14px; font-weight: 700; box-shadow: 0 10px 30px rgba(105,125,55,0.45); opacity: 0; pointer-events: none; transition: opacity 0.3s, transform 0.3s; z-index: 999; }
.toast.show { opacity: 1; transform: translateX(-50%) translateY(0) scale(1); }
.spinner { display: inline-block; width: 14px; height: 14px; border: 2px solid rgba(255,255,255,0.4); border-top-color: #fff; border-radius: 50%; animation: spin 0.7s linear infinite; vertical-align: -2px; }

@media (max-width: 760px) {
  .charts { grid-template-columns: 1fr; }
}
@media (max-width: 820px) {
  .row { grid-template-columns: 28px 36px 1fr 250px 60px; font-size: 12px; gap: 6px; }
  .editor input { width: 74px; }
}
@media (max-width: 600px) {
  .row { grid-template-columns: 26px 30px 1fr; grid-row-gap: 6px; }
  .row.head .c-price, .row.head .c-act { display: none; }
  .c-price { grid-column: 1 / -1; }
  .c-act { grid-column: 1 / -1; justify-content: flex-start; }
  .editor { justify-content: flex-start; }
  .tool .hint { min-width: 100%; }
  .barrow { grid-template-columns: 78px 1fr auto; }
}
</style>
