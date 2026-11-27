<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { listAdminRestaurants, updateRestaurantDelivery, listMinOrderLogs } from '../../api/admin.js'
import { adminSession } from '../../store/admin.js'
import { shopImage } from '../../utils/images.js'

const rows = ref([])
const logs = ref([])
const loading = ref(true)
const errMsg = ref('')
const keyword = ref('')
const statusFilter = ref('all')   // all | open | closed
const savingId = ref(0)

const toastMsg = ref('')
const toastShow = ref(false)
let toastTimer = null
function showToast(msg) {
  toastMsg.value = msg
  toastShow.value = true
  clearTimeout(toastTimer)
  toastTimer = setTimeout(() => (toastShow.value = false), 2200)
}

// 把后端字段摊成「原值 + 编辑值」，dirty 用来决定保存按钮是否可点
function toRow(r) {
  return {
    ...r,
    minOrder: Number(r.minOrder) || 0,
    deliveryFee: Number(r.deliveryFee) || 0,
    openStatus: Number(r.openStatus) === 0 ? 0 : 1,
    editMinOrder: Number(r.minOrder) || 0,
    editDeliveryFee: Number(r.deliveryFee) || 0,
    editEta: r.eta || '',
    editOpenStatus: Number(r.openStatus) === 0 ? 0 : 1
  }
}

async function loadAll() {
  loading.value = true
  errMsg.value = ''
  try {
    const [list, logList] = await Promise.all([listAdminRestaurants(), listMinOrderLogs(20)])
    rows.value = (list || []).map(toRow)
    logs.value = logList || []
  } catch (e) {
    errMsg.value = e.message || '加载失败'
  } finally {
    loading.value = false
  }
}
onMounted(loadAll)
onUnmounted(() => clearTimeout(toastTimer))

const filtered = computed(() => {
  const kw = keyword.value.trim().toLowerCase()
  return rows.value.filter((r) => {
    if (statusFilter.value === 'open' && r.openStatus !== 1) return false
    if (statusFilter.value === 'closed' && r.openStatus !== 0) return false
    if (!kw) return true
    return String(r.name).toLowerCase().includes(kw) || String(r.cat || '').toLowerCase().includes(kw)
  })
})

const stats = computed(() => {
  const list = rows.value
  const sum = list.reduce((s, r) => s + (Number(r.minOrder) || 0), 0)
  return {
    total: list.length,
    avg: list.length ? sum / list.length : 0,
    free: list.filter((r) => (Number(r.minOrder) || 0) === 0).length,
    closed: list.filter((r) => r.openStatus === 0).length
  }
})

function money(v) { return '¥' + (Number(v) || 0).toFixed(2) }
function round2(v) { return Math.round((Number(v) || 0) * 100) / 100 }

function dirty(r) {
  return round2(r.editMinOrder) !== round2(r.minOrder)
    || round2(r.editDeliveryFee) !== round2(r.deliveryFee)
    || String(r.editEta || '') !== String(r.eta || '')
    || Number(r.editOpenStatus) !== Number(r.openStatus)
}

function resetRow(r) {
  r.editMinOrder = r.minOrder
  r.editDeliveryFee = r.deliveryFee
  r.editEta = r.eta || ''
  r.editOpenStatus = r.openStatus
}

async function save(r) {
  const minOrder = round2(r.editMinOrder)
  const deliveryFee = round2(r.editDeliveryFee)
  if (!Number.isFinite(minOrder) || minOrder < 0 || minOrder > 999) {
    showToast('起送价需在 0 ~ 999 元之间')
    return
  }
  if (!Number.isFinite(deliveryFee) || deliveryFee < 0 || deliveryFee > 99) {
    showToast('配送费需在 0 ~ 99 元之间')
    return
  }
  savingId.value = r.id
  try {
    const res = await updateRestaurantDelivery(r.id, {
      minOrder,
      deliveryFee,
      eta: r.editEta,
      openStatus: r.editOpenStatus,
      operator: adminSession.account || 'admin'
    })
    // 以服务端返回值为准回填，避免前端四舍五入和数据库 scale 不一致
    r.minOrder = Number(res.minOrder)
    r.deliveryFee = Number(res.deliveryFee)
    r.eta = res.eta || ''
    r.openStatus = Number(res.openStatus)
    resetRow(r)
    showToast(r.name + '：起送 ' + money(r.minOrder) + ' · 配送 ' + money(r.deliveryFee))
    logs.value = (await listMinOrderLogs(20)) || []
  } catch (e) {
    showToast(e.message || '保存失败')
  } finally {
    savingId.value = 0
  }
}
</script>

<template>
  <div class="page">
    <div class="page-head">
      <div>
        <h1>🛵 店铺起送价管理</h1>
        <p>
          这里改的就是 <code>restaurant.min_order</code> / <code>delivery_fee</code>，与前台店铺页、结算页读同一份数据：
          改完用户刷新页面，购物车底部「还差 ¥x 起送」立刻按新值算。每次金额变动都会留一条调整记录。
        </p>
      </div>
      <button class="refresh" :disabled="loading" @click="loadAll">↻ 刷新</button>
    </div>

    <div v-if="loading" class="state"><span class="spinner"></span> 加载中…</div>
    <div v-else-if="errMsg" class="state error">{{ errMsg }} <button class="retry" @click="loadAll">重试</button></div>

    <div v-else class="stack">
      <!-- 概览 -->
      <section class="kpis">
        <div class="kpi"><span class="num">{{ stats.total }}</span><span class="lab">店铺总数</span></div>
        <div class="kpi"><span class="num">{{ money(stats.avg) }}</span><span class="lab">平均起送价</span></div>
        <div class="kpi accent"><span class="num">{{ stats.free }}</span><span class="lab">不设起送门槛</span></div>
        <div class="kpi"><span class="num">{{ stats.closed }}</span><span class="lab">已打烊</span></div>
      </section>

      <!-- 列表 -->
      <section class="card">
        <div class="card-head">
          <h2>🏪 店铺（{{ filtered.length }} / {{ rows.length }}）</h2>
          <div class="tools">
            <div class="chips">
              <button :class="{ on: statusFilter === 'all' }" @click="statusFilter = 'all'">全部</button>
              <button :class="{ on: statusFilter === 'open' }" @click="statusFilter = 'open'">营业中</button>
              <button :class="{ on: statusFilter === 'closed' }" @click="statusFilter = 'closed'">已打烊</button>
            </div>
            <input v-model="keyword" class="search" type="search" placeholder="搜店铺名 / 分类…" />
          </div>
        </div>

        <div class="rows">
          <div class="row head">
            <span>店铺</span><span>起送价</span><span>配送费</span><span>送达文案</span><span>营业</span><span></span>
          </div>
          <div
            v-for="r in filtered"
            :key="r.id"
            class="row"
            :class="{ dirty: dirty(r), saving: savingId === r.id }"
          >
            <div class="shop">
              <img class="emoji" :src="shopImage(r)" :alt="r.name" loading="lazy" />
              <div class="shop-text">
                <strong>{{ r.name }}</strong>
                <small>{{ r.cat || '未分类' }} · #{{ r.id }}<span v-if="r.minOrder === 0" class="tag">免起送</span></small>
              </div>
            </div>
            <label class="money">
              <span>¥</span>
              <input type="number" min="0" max="999" step="1" v-model.number="r.editMinOrder" />
            </label>
            <label class="money">
              <span>¥</span>
              <input type="number" min="0" max="99" step="0.5" v-model.number="r.editDeliveryFee" />
            </label>
            <input class="eta" v-model="r.editEta" maxlength="16" placeholder="如 30分钟" />
            <label class="sw" :title="r.editOpenStatus === 1 ? '营业中' : '已打烊'">
              <input type="checkbox" v-model="r.editOpenStatus" :true-value="1" :false-value="0" />
              <span></span>
            </label>
            <div class="acts">
              <button v-if="dirty(r)" class="save" :disabled="savingId === r.id" @click="save(r)">
                {{ savingId === r.id ? '保存中' : '保存' }}
              </button>
              <button v-else-if="r.minOrder === 0" class="ghost">免起送</button>
              <button v-else class="ghost" disabled>{{ money(r.minOrder) }}</button>
            </div>
          </div>
        </div>
        <p v-if="!filtered.length" class="empty">没有匹配的店铺，换个关键词试试。</p>
      </section>

      <!-- 调整记录 -->
      <section class="card">
        <div class="card-head">
          <h2>🧾 最近起送价调整</h2>
          <span class="hint">只记金额变动（起送价 / 配送费），最多 100 条</span>
        </div>
        <div v-if="!logs.length" class="empty">还没有调整记录，改一次金额就会出现。</div>
        <div v-else class="logrows">
          <div class="logrow head"><span>时间</span><span>店铺</span><span>起送价</span><span>配送费</span><span>操作人</span></div>
          <div class="logrow" v-for="l in logs" :key="l.id">
            <span class="t">{{ l.createdAt }}</span>
            <span class="n">{{ l.restaurantName }}</span>
            <span class="d">{{ money(l.oldMinOrder) }} → <b>{{ money(l.newMinOrder) }}</b></span>
            <span class="d">{{ money(l.oldDeliveryFee) }} → <b>{{ money(l.newDeliveryFee) }}</b></span>
            <span class="op">{{ l.operator || 'admin' }}</span>
          </div>
        </div>
      </section>
    </div>

    <div class="toast" :class="{ show: toastShow }">{{ toastMsg }}</div>
  </div>
</template>

<style scoped>
.page { max-width: 1120px; animation: adIn 0.4s ease both; }
.page-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.page-head h1 { font-size: 22px; font-weight: 900; color: #0c3d39; position: relative; padding-left: 14px; }
.page-head h1::before { content: ""; position: absolute; left: 0; top: 4px; bottom: 4px; width: 5px; border-radius: 4px; background: linear-gradient(180deg, #00b894, #00cec9); }
.page-head p { margin-top: 6px; font-size: 13px; color: #6f8c88; line-height: 1.7; max-width: 720px; }
.page-head code { background: #eef8f6; color: #0c8f7f; padding: 1px 6px; border-radius: 6px; font-size: 12px; }
.refresh { border: 1.5px solid #d6e6e3; background: #fff; color: #0c8f7f; border-radius: 10px; padding: 9px 16px; font-weight: 700; font-size: 13px; cursor: pointer; }
.refresh:hover:not(:disabled) { background: #f3fbfa; }
.refresh:disabled { opacity: 0.6; cursor: default; }

.state { text-align: center; padding: 40px; color: #6f8c88; }
.state.error { color: #c0392b; }
.retry { margin-left: 8px; border: 1px solid #f0c9c0; background: #fff4f1; color: #d9533c; border-radius: 8px; padding: 6px 12px; cursor: pointer; font-size: 12px; }
.stack { display: flex; flex-direction: column; gap: 18px; }

.kpis { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.kpi { background: #fff; border: 1px solid #e9f0ef; border-radius: 18px; padding: 16px 18px; box-shadow: 0 10px 24px rgba(15, 61, 57, 0.06); display: flex; flex-direction: column; gap: 6px; }
.kpi .num { font-size: 22px; font-weight: 900; color: #0c3d39; }
.kpi .lab { font-size: 12px; color: #6f8c88; font-weight: 700; }
.kpi.accent { background: linear-gradient(135deg, #e9fbf7, #f4fffd); border-color: #c8eee6; }
.kpi.accent .num { color: #0c8f7f; }

.card { background: #fff; border-radius: 20px; padding: 18px; box-shadow: 0 10px 30px rgba(15, 61, 57, 0.08); border: 1px solid #e9f0ef; }
.card-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-bottom: 14px; flex-wrap: wrap; }
.card-head h2 { font-size: 16px; font-weight: 800; color: #0c3d39; }
.hint { font-size: 11px; color: #94aaa7; }

.tools { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.chips { display: flex; gap: 4px; background: #f2f8f7; padding: 3px; border-radius: 10px; }
.chips button { border: none; background: transparent; color: #6f8c88; font-size: 12px; font-weight: 700; padding: 6px 10px; border-radius: 8px; cursor: pointer; }
.chips button.on { background: #fff; color: #0c8f7f; box-shadow: 0 2px 6px rgba(15, 61, 57, 0.1); }
.search { width: 190px; padding: 8px 12px; border: 1.5px solid #e0e8e7; border-radius: 10px; font-size: 13px; background: #f7fffc; }
.search:focus { border-color: #00cec9; box-shadow: 0 0 0 3px rgba(0, 206, 201, 0.15); outline: none; }

.rows { display: flex; flex-direction: column; gap: 6px; }
.row {
  display: grid;
  grid-template-columns: minmax(200px, 1.5fr) 118px 118px 130px 56px 92px;
  align-items: center; gap: 10px;
  padding: 6px 8px; border-radius: 12px;
}
.row.head { font-size: 11px; color: #94aaa7; font-weight: 700; padding: 0 8px 4px; }
.row:not(.head):hover { background: #f3fbfa; }
.row.dirty { background: #fffdf3; box-shadow: inset 0 0 0 1px #f3e3ac; }
.row.saving { opacity: 0.7; }

.shop { display: flex; align-items: center; gap: 10px; min-width: 0; }
.shop .emoji { width: 42px; height: 34px; object-fit: cover; background: #f2f8f7; border-radius: 10px; flex: none; }
.shop-text { display: flex; flex-direction: column; min-width: 0; }
.shop-text strong { font-size: 13px; color: #0c3d39; font-weight: 800; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.shop-text small { font-size: 11px; color: #94aaa7; }
.tag { margin-left: 6px; background: #e9fbf7; color: #0c8f7f; border-radius: 6px; padding: 0 5px; font-size: 10px; }

.money { position: relative; display: block; }
.money span { position: absolute; left: 9px; top: 50%; transform: translateY(-50%); font-size: 12px; color: #94aaa7; }
.money input { width: 100%; padding: 9px 8px 9px 22px; border: 1.5px solid #e0e8e7; border-radius: 10px; font-size: 13px; font-weight: 700; color: #0c3d39; background: #f7fffc; text-align: right; }
.eta { width: 100%; padding: 9px 10px; border: 1.5px solid #e0e8e7; border-radius: 10px; font-size: 13px; background: #f7fffc; }
.money input:focus, .eta:focus { border-color: #00cec9; box-shadow: 0 0 0 3px rgba(0, 206, 201, 0.15); outline: none; }

.sw { display: flex; justify-content: center; }
.sw input { width: 18px; height: 18px; accent-color: #00b894; cursor: pointer; }

.acts { display: flex; justify-content: flex-end; }
.save { border: none; background: linear-gradient(135deg, #00b894, #00cec9); color: #fff; border-radius: 9px; padding: 8px 14px; font-size: 12px; font-weight: 800; cursor: pointer; box-shadow: 0 6px 14px rgba(0, 150, 136, 0.3); }
.save:hover:not(:disabled) { transform: translateY(-1px); }
.save:disabled { opacity: 0.6; cursor: default; }
.ghost { border: 1px solid #e0e8e7; background: #fff; color: #94aaa7; border-radius: 9px; padding: 8px 12px; font-size: 12px; font-weight: 700; }
.ghost[disabled] { cursor: default; }

.empty { text-align: center; color: #94aaa7; font-size: 13px; padding: 18px 0 6px; }

.logrows { display: flex; flex-direction: column; gap: 4px; }
.logrow { display: grid; grid-template-columns: 150px 1fr 150px 150px 90px; gap: 10px; align-items: center; font-size: 12px; padding: 8px; border-radius: 10px; }
.logrow.head { font-size: 11px; color: #94aaa7; font-weight: 700; padding: 0 8px 4px; }
.logrow:not(.head):hover { background: #f7fbfa; }
.logrow .t { color: #94aaa7; }
.logrow .n { color: #0c3d39; font-weight: 700; }
.logrow .d { color: #6f8c88; }
.logrow .d b { color: #0c8f7f; }
.logrow .op { color: #94aaa7; text-align: right; }

.toast { position: fixed; top: 28px; left: 50%; transform: translateX(-50%) translateY(-20px) scale(0.95); background: linear-gradient(135deg, #00b894, #00cec9); color: #fff; padding: 13px 24px; border-radius: 14px; font-weight: 700; box-shadow: 0 10px 30px rgba(0, 150, 136, 0.45); opacity: 0; pointer-events: none; transition: opacity 0.3s, transform 0.3s; z-index: 999; }
.toast.show { opacity: 1; transform: translateX(-50%) translateY(0) scale(1); }
.spinner { display: inline-block; width: 14px; height: 14px; border: 2px solid rgba(0, 206, 201, 0.3); border-top-color: #00cec9; border-radius: 50%; animation: spin 0.7s linear infinite; vertical-align: -2px; }
@keyframes spin { to { transform: rotate(360deg); } }

@media (max-width: 900px) {
  .kpis { grid-template-columns: repeat(2, 1fr); }
  .row { grid-template-columns: minmax(160px, 1.4fr) 96px 96px 56px 80px; }
  .row .eta, .row.head span:nth-child(4) { display: none; }
  .logrow { grid-template-columns: 118px 1fr 120px 80px; }
  .logrow .op, .logrow.head span:nth-child(5) { display: none; }
}
</style>
