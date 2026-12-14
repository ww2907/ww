<script setup>
/**
 * 后台 · 店铺管理
 *
 * 覆盖 restaurant 表的完整增删改查：
 *   - 列表：门头图 + 店名 + 分类一眼可见；起送价 / 配送费 / 送达文案可就地改（改完点保存）；
 *   - 编辑弹窗：店名、门头图、分类、简介、标签、评分、距离、金额、营业状态一次改全；
 *   - 新增 / 删除：删除会连带清掉店内菜品，二次确认时明确写出影响。
 *
 * 数据与前台首页、搜索、店铺页同源，改完刷新前台立刻生效。
 */
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { listAdminRestaurants, updateRestaurantDelivery, saveRestaurant, removeRestaurant, listMinOrderLogs } from '../../api/admin.js'
import { adminSession } from '../../store/admin.js'
import { shopImage } from '../../utils/images.js'
import ImageUploader from '../../components/ImageUploader.vue'

const rows = ref([])
const logs = ref([])
const loading = ref(true)
const errMsg = ref('')
const keyword = ref('')
const statusFilter = ref('all')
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

// ---------- 编辑器 ----------
const editorOpen = ref(false)
const editorMode = ref('create')
const form = ref(emptyForm())
const saving = ref(false)
const formErr = ref('')

// ---------- 删除确认 ----------
const confirmOpen = ref(false)
const confirmTarget = ref(null)
const deleting = ref(false)

function emptyForm() {
  return {
    id: null, name: '', image: '', emoji: '', cat: '', desc: '', tags: '',
    rating: 4.5, distance: '', sort: 0,
    minOrder: 20, deliveryFee: 0, eta: '30分钟', openStatus: 1
  }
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

async function saveDelivery(r) {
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

// ---------- 新增 / 编辑 ----------
function openCreate() {
  editorMode.value = 'create'
  form.value = emptyForm()
  formErr.value = ''
  editorOpen.value = true
}

function openEdit(r) {
  editorMode.value = 'edit'
  form.value = {
    id: r.id,
    name: r.name || '',
    image: r.image || '',
    emoji: r.emoji || '',
    cat: r.cat || '',
    desc: r.desc || '',
    tags: r.tags || '',
    rating: Number(r.rating) || 0,
    distance: r.distance || '',
    sort: Number(r.sort) || 0,
    minOrder: Number(r.minOrder) || 0,
    deliveryFee: Number(r.deliveryFee) || 0,
    eta: r.eta || '',
    openStatus: Number(r.openStatus) === 0 ? 0 : 1
  }
  formErr.value = ''
  editorOpen.value = true
}

function closeEditor() {
  if (saving.value) return
  editorOpen.value = false
}

async function submitForm() {
  const name = String(form.value.name || '').trim()
  if (!name) { formErr.value = '店铺名称不能为空'; return }
  if (name.length > 32) { formErr.value = '店铺名称最多 32 个字'; return }

  const minOrder = round2(form.value.minOrder)
  const deliveryFee = round2(form.value.deliveryFee)
  if (!Number.isFinite(minOrder) || minOrder < 0 || minOrder > 999) { formErr.value = '起送价需在 0 ~ 999 元之间'; return }
  if (!Number.isFinite(deliveryFee) || deliveryFee < 0 || deliveryFee > 99) { formErr.value = '配送费需在 0 ~ 99 元之间'; return }

  const rating = Number(form.value.rating)
  if (!Number.isFinite(rating) || rating < 0 || rating > 5) { formErr.value = '评分需在 0 ~ 5 之间'; return }

  saving.value = true
  formErr.value = ''
  try {
    await saveRestaurant({
      id: form.value.id || undefined,
      name,
      image: form.value.image || '',
      emoji: form.value.emoji || '',
      cat: form.value.cat || '',
      desc: form.value.desc || '',
      tags: form.value.tags || '',
      rating,
      distance: form.value.distance || '',
      sort: Number(form.value.sort) || 0,
      minOrder,
      deliveryFee,
      eta: form.value.eta || '',
      openStatus: Number(form.value.openStatus) === 0 ? 0 : 1
    })
    editorOpen.value = false
    await loadAll()
    showToast(editorMode.value === 'create' ? '店铺已新增' : '店铺已保存')
  } catch (e) {
    formErr.value = e.message || '保存失败'
  } finally {
    saving.value = false
  }
}

// ---------- 删除 ----------
function askDelete(r) {
  confirmTarget.value = r
  confirmOpen.value = true
}

async function doDelete() {
  const r = confirmTarget.value
  if (!r) return
  deleting.value = true
  try {
    const res = await removeRestaurant(r.id)
    confirmOpen.value = false
    confirmTarget.value = null
    await loadAll()
    const extra = res && res.removedDishes ? `（连带 ${res.removedDishes} 道菜）` : ''
    showToast(`「${r.name}」已删除${extra}`)
  } catch (e) {
    showToast(e.message || '删除失败')
  } finally {
    deleting.value = false
  }
}
</script>

<template>
  <div class="page">
    <div class="page-head">
      <div>
        <h1>🏪 店铺管理</h1>
        <p>
          店名、门头图和起送价都写在同一张 <code>restaurant</code> 表：前台首页、搜索、店铺页读的就是这份数据，
          改完用户刷新页面立刻生效。每次金额变动仍会留一条调整记录。
        </p>
      </div>
      <div class="head-tools">
        <button class="refresh" :disabled="loading" @click="loadAll">↻ 刷新</button>
        <button class="add" @click="openCreate">+ 新增店铺</button>
      </div>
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
          <h2>🏬 店铺（{{ filtered.length }} / {{ rows.length }}）</h2>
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
            <span>店铺</span><span>起送价</span><span>配送费</span><span>送达文案</span><span>营业</span><span class="ta-r">操作</span>
          </div>
          <div
            v-for="r in filtered"
            :key="r.id"
            class="row"
            :class="{ dirty: dirty(r), saving: savingId === r.id }"
          >
            <div class="shop">
              <img class="thumb" :src="shopImage(r)" :alt="r.name" loading="lazy" @click="openEdit(r)" />
              <div class="shop-text">
                <strong>{{ r.name }}</strong>
                <small>
                  {{ r.cat || '未分类' }} · #{{ r.id }}
                  <span v-if="Number(r.minOrder) === 0" class="tag">免起送</span>
                  <span v-if="r.image" class="tag img">自定义图</span>
                </small>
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
              <template v-if="dirty(r)">
                <button class="save" :disabled="savingId === r.id" @click="saveDelivery(r)">
                  {{ savingId === r.id ? '保存中' : '保存' }}
                </button>
                <button class="ghost" :disabled="savingId === r.id" @click="resetRow(r)">撤销</button>
              </template>
              <template v-else>
                <button class="edit" @click="openEdit(r)">编辑</button>
                <button class="del" @click="askDelete(r)">删除</button>
              </template>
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

    <!-- ============ 编辑器 + 删除确认 ============ -->
    <!-- Teleport 到 body：页面根节点的入场动画 transform 会让 fixed 弹窗按整页高度居中 -->
    <Teleport to="body">
      <transition name="mask">
        <div v-if="editorOpen" class="overlay" @click.self="closeEditor">
          <div class="modal">
          <header class="modal-head">
            <div>
              <h3>{{ editorMode === 'create' ? '新增店铺' : '编辑店铺' }}</h3>
              <small>{{ editorMode === 'create' ? '新建后可在菜品管理里给它加菜' : '#' + form.id }}</small>
            </div>
            <button class="x" @click="closeEditor" aria-label="关闭">✕</button>
          </header>

          <div class="modal-body">
            <ImageUploader
              v-model="form.image"
              kind="shop"
              :fallback="shopImage({ name: form.name, image: '', cat: form.cat })"
              :size="108"
            />

            <div class="grid">
              <label class="fld span2">
                <span class="lab">店铺名称 <i>*</i></span>
                <input v-model="form.name" maxlength="32" placeholder="如：巷子口牛肉面" />
              </label>

              <label class="fld">
                <span class="lab">分类</span>
                <input v-model="form.cat" maxlength="16" placeholder="如：面食 / 火锅 / 饮品" />
              </label>

              <label class="fld">
                <span class="lab">评分（0 ~ 5）</span>
                <input v-model.number="form.rating" type="number" min="0" max="5" step="0.1" />
              </label>

              <label class="fld">
                <span class="lab">起送价（元）</span>
                <input v-model.number="form.minOrder" type="number" min="0" max="999" step="1" />
              </label>

              <label class="fld">
                <span class="lab">配送费（元）</span>
                <input v-model.number="form.deliveryFee" type="number" min="0" max="99" step="0.5" />
              </label>

              <label class="fld">
                <span class="lab">送达文案</span>
                <input v-model="form.eta" maxlength="16" placeholder="如 30分钟" />
              </label>

              <label class="fld">
                <span class="lab">距离文案</span>
                <input v-model="form.distance" maxlength="16" placeholder="如 320m / 1.2km" />
              </label>

              <label class="fld span2">
                <span class="lab">简介</span>
                <textarea v-model="form.desc" rows="2" maxlength="200" placeholder="一句话介绍这家店，前台店铺页会展示"></textarea>
              </label>

              <label class="fld span2">
                <span class="lab">标签（逗号分隔）</span>
                <input v-model="form.tags" maxlength="120" placeholder="如：汤头浓郁,现拉面" />
              </label>

              <label class="fld">
                <span class="lab">排序（越大越靠前）</span>
                <input v-model.number="form.sort" type="number" step="1" />
              </label>

              <div class="fld switch-fld">
                <span class="lab">营业状态</span>
                <label class="sw big">
                  <input type="checkbox" v-model="form.openStatus" :true-value="1" :false-value="0" />
                  <span></span>
                </label>
                <em>{{ Number(form.openStatus) === 1 ? '营业中' : '已打烊' }}</em>
              </div>
            </div>

            <p v-if="formErr" class="form-err">{{ formErr }}</p>
          </div>

          <footer class="modal-foot">
            <button class="btn ghost" :disabled="saving" @click="closeEditor">取消</button>
            <button class="btn primary" :disabled="saving" @click="submitForm">
              {{ saving ? '保存中…' : '保存' }}
            </button>
          </footer>
          </div>
        </div>
      </transition>

      <transition name="mask">
        <div v-if="confirmOpen" class="overlay" @click.self="confirmOpen = false">
          <div class="modal confirm">
            <h3>确认删除店铺？</h3>
            <p>
              即将删除 <b>「{{ confirmTarget?.name }}」</b>，会<b>连带删除该店全部菜品</b>，
              前台首页与搜索结果里也会消失，且无法撤销。历史订单保留的是店名快照，不受影响。
            </p>
            <div class="modal-foot">
              <button class="btn ghost" @click="confirmOpen = false">取消</button>
              <button class="btn danger" :disabled="deleting" @click="doDelete">
                {{ deleting ? '删除中…' : '确认删除' }}
              </button>
            </div>
          </div>
        </div>
      </transition>
    </Teleport>

    <div class="toast" :class="{ show: toastShow }">{{ toastMsg }}</div>
  </div>
</template>

<style scoped>
.page { max-width: 1120px; animation: adIn 0.4s ease both; }
.page-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.page-head h1 { font-size: 22px; font-weight: 900; color: #3d4a28; position: relative; padding-left: 14px; }
.page-head h1::before { content: ""; position: absolute; left: 0; top: 4px; bottom: 4px; width: 5px; border-radius: 4px; background: linear-gradient(180deg, #86ac3e, #a6c85f); }
.page-head p { margin-top: 6px; font-size: 13px; color: #8b956c; line-height: 1.7; max-width: 700px; }
.page-head code { background: #f2f7e4; color: #7ba239; padding: 1px 6px; border-radius: 6px; font-size: 12px; }
.head-tools { display: flex; align-items: center; gap: 10px; }
.refresh { border: 1.5px solid #e6ead3; background: #fff; color: #7ba239; border-radius: 10px; padding: 9px 16px; font-weight: 700; font-size: 13px; cursor: pointer; }
.refresh:hover:not(:disabled) { background: #f7faee; }
.refresh:disabled { opacity: 0.6; cursor: default; }
.add { border: none; background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; border-radius: 10px; padding: 9px 16px; font-weight: 800; font-size: 13px; cursor: pointer; box-shadow: 0 6px 16px rgba(105,125,55,0.28); }
.add:hover { transform: translateY(-1px); }

.state { text-align: center; padding: 40px; color: #8b956c; }
.state.error { color: #c0392b; }
.retry { margin-left: 8px; border: 1px solid #f0c9c0; background: #fff4f1; color: #d9533c; border-radius: 8px; padding: 6px 12px; cursor: pointer; font-size: 12px; }
.stack { display: flex; flex-direction: column; gap: 18px; }

.kpis { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.kpi { background: #fff; border: 1px solid #eff1de; border-radius: 18px; padding: 16px 18px; box-shadow: 0 10px 24px rgba(63,74,44,0.06); display: flex; flex-direction: column; gap: 6px; }
.kpi .num { font-size: 22px; font-weight: 900; color: #3d4a28; }
.kpi .lab { font-size: 12px; color: #8b956c; font-weight: 700; }
.kpi.accent { background: linear-gradient(135deg, #f2f9e6, #f8fdf0); border-color: #e0ebc2; }
.kpi.accent .num { color: #6f9433; }

.card { background: #fff; border-radius: 20px; padding: 18px; box-shadow: 0 10px 30px rgba(63,74,44,0.08); border: 1px solid #eff1de; }
.card-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-bottom: 14px; flex-wrap: wrap; }
.card-head h2 { font-size: 16px; font-weight: 800; color: #3d4a28; }
.hint { font-size: 11px; color: #9aa482; }

.tools { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.chips { display: flex; gap: 4px; background: #f5f7e9; padding: 3px; border-radius: 10px; }
.chips button { border: none; background: transparent; color: #8b956c; font-size: 12px; font-weight: 700; padding: 6px 10px; border-radius: 8px; cursor: pointer; }
.chips button.on { background: #fff; color: #7ba239; box-shadow: 0 2px 6px rgba(63,74,44,0.1); }
.search { width: 190px; padding: 8px 12px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 13px; background: #f7f9ec; }
.search:focus { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); outline: none; }

.rows { display: flex; flex-direction: column; gap: 6px; }
.row {
  display: grid;
  grid-template-columns: minmax(190px, 1.4fr) 112px 112px 120px 56px 150px;
  align-items: center; gap: 10px;
  padding: 6px 8px; border-radius: 12px;
}
.row.head { font-size: 11px; color: #9aa482; font-weight: 700; padding: 0 8px 4px; }
.ta-r { text-align: right; }
.row:not(.head):hover { background: #f7faee; }
.row.dirty { background: #fffdf3; box-shadow: inset 0 0 0 1px #f3e3ac; }
.row.saving { opacity: 0.7; }

.shop { display: flex; align-items: center; gap: 10px; min-width: 0; }
.shop .thumb { width: 48px; height: 38px; object-fit: cover; background: #f5f7e9; border-radius: 10px; flex: none; cursor: pointer; transition: transform 0.2s; }
.shop .thumb:hover { transform: scale(1.05); }
.shop-text { display: flex; flex-direction: column; min-width: 0; gap: 2px; }
.shop-text strong { font-size: 13px; color: #3d4a28; font-weight: 800; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.shop-text small { font-size: 11px; color: #9aa482; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tag { margin-left: 6px; background: #f2f9e6; color: #7ba239; border-radius: 6px; padding: 0 5px; font-size: 10px; }
.tag.img { background: #eef4ff; color: #4a7fd4; }

.money { position: relative; display: block; }
.money span { position: absolute; left: 9px; top: 50%; transform: translateY(-50%); font-size: 12px; color: #9aa482; }
.money input { width: 100%; padding: 9px 8px 9px 22px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 13px; font-weight: 700; color: #3d4a28; background: #f7f9ec; text-align: right; }
.eta { width: 100%; padding: 9px 10px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 13px; background: #f7f9ec; }
.money input:focus, .eta:focus { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); outline: none; }

.sw input { display: none; }
.sw span { display: block; width: 38px; height: 22px; border-radius: 20px; background: #e3e8d2; position: relative; cursor: pointer; transition: background 0.2s; margin: 0 auto; }
.sw span::after { content: ""; position: absolute; top: 3px; left: 3px; width: 16px; height: 16px; border-radius: 50%; background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,0.2); transition: transform 0.2s; }
.sw input:checked + span { background: linear-gradient(135deg, #86ac3e, #a6c85f); }
.sw input:checked + span::after { transform: translateX(16px); }
.sw.big span { width: 44px; height: 26px; margin: 0; }
.sw.big span::after { width: 20px; height: 20px; }
.sw.big input:checked + span::after { transform: translateX(18px); }

.acts { display: flex; justify-content: flex-end; gap: 6px; }
.save { border: none; background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; border-radius: 9px; padding: 8px 14px; font-size: 12px; font-weight: 800; cursor: pointer; box-shadow: 0 6px 14px rgba(105,125,55,0.3); }
.save:hover:not(:disabled) { transform: translateY(-1px); }
.save:disabled { opacity: 0.6; cursor: default; }
.edit { border: 1.5px solid #d8e3b4; background: #fff; color: #6f9433; border-radius: 9px; padding: 7px 12px; font-size: 12px; font-weight: 700; cursor: pointer; }
.edit:hover { background: #f4f9e6; }
.del { border: 1px solid #f0c9c0; background: #fff4f1; color: #d9533c; border-radius: 9px; padding: 7px 10px; font-size: 12px; cursor: pointer; }
.del:hover { background: #ffe6e0; }
.ghost { border: 1px solid #e6ead3; background: #fff; color: #9aa482; border-radius: 9px; padding: 8px 12px; font-size: 12px; font-weight: 700; cursor: pointer; }
.ghost:disabled { cursor: default; opacity: 0.6; }

.empty { text-align: center; color: #9aa482; font-size: 13px; padding: 18px 0 6px; }

.logrows { display: flex; flex-direction: column; gap: 4px; }
.logrow { display: grid; grid-template-columns: 150px 1fr 150px 150px 90px; gap: 10px; align-items: center; font-size: 12px; padding: 8px; border-radius: 10px; }
.logrow.head { font-size: 11px; color: #9aa482; font-weight: 700; padding: 0 8px 4px; }
.logrow:not(.head):hover { background: #f8faf0; }
.logrow .t { color: #9aa482; }
.logrow .n { color: #3d4a28; font-weight: 700; }
.logrow .d { color: #8b956c; }
.logrow .d b { color: #7ba239; }
.logrow .op { color: #9aa482; text-align: right; }

/* ---------- 弹窗 ---------- */
.overlay { position: fixed; inset: 0; background: rgba(45,55,30,0.38); backdrop-filter: blur(3px); display: grid; place-items: center; z-index: 900; padding: 20px; }
.modal { width: min(660px, 100%); max-height: 88vh; overflow: auto; background: #fff; border-radius: 22px; box-shadow: 0 30px 70px rgba(45,55,30,0.28); animation: pop 0.22s ease both; }
.modal-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 20px 22px 12px; border-bottom: 1px solid #f2f4e8; position: sticky; top: 0; background: #fff; border-radius: 22px 22px 0 0; z-index: 2; }
.modal-head h3 { font-size: 17px; font-weight: 900; color: #3d4a28; }
.modal-head small { font-size: 11px; color: #9aa482; }
.x { border: none; background: #f5f7e9; color: #8b956c; width: 30px; height: 30px; border-radius: 9px; cursor: pointer; font-size: 13px; }
.x:hover { background: #eef1de; }
.modal-body { padding: 18px 22px 4px; }
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-top: 16px; }
.fld { display: flex; flex-direction: column; gap: 6px; }
.fld.span2 { grid-column: span 2; }
.fld .lab { font-size: 12px; font-weight: 800; color: #5d6b3c; }
.fld .lab i { color: #d9533c; font-style: normal; }
.fld input, .fld textarea { width: 100%; padding: 10px 12px; border: 1.5px solid #e6ead3; border-radius: 11px; font-size: 13px; background: #f9fbf1; color: #3d4a28; font-family: inherit; }
.fld input:focus, .fld textarea:focus { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.16); outline: none; }
.fld textarea { resize: vertical; }
.switch-fld { flex-direction: row; align-items: center; gap: 10px; }
.switch-fld .lab { flex: none; }
.switch-fld em { font-size: 11px; color: #9aa482; font-style: normal; }
.form-err { margin: 14px 0 0; font-size: 12px; color: #d9533c; background: #fff4f1; border: 1px solid #f7ded7; border-radius: 10px; padding: 9px 12px; }
.modal-foot { display: flex; justify-content: flex-end; gap: 10px; padding: 16px 22px 20px; }
.btn { border: none; border-radius: 11px; padding: 10px 20px; font-size: 13px; font-weight: 800; cursor: pointer; }
.btn.ghost { background: #f5f7e9; color: #6b7550; }
.btn.ghost:hover { background: #eef1de; }
.btn.primary { background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; box-shadow: 0 8px 18px rgba(105,125,55,0.3); }
.btn.primary:hover:not(:disabled) { transform: translateY(-1px); }
.btn.danger { background: #d9533c; color: #fff; }
.btn:disabled { opacity: 0.65; cursor: default; }
.modal.confirm { width: min(440px, 100%); padding: 24px 24px 8px; }
.modal.confirm h3 { font-size: 17px; font-weight: 900; color: #3d4a28; }
.modal.confirm p { margin-top: 10px; font-size: 13px; color: #6b7550; line-height: 1.7; }
.modal.confirm b { color: #3d4a28; }

.mask-enter-active, .mask-leave-active { transition: opacity 0.2s; }
.mask-enter-from, .mask-leave-to { opacity: 0; }
@keyframes pop { from { transform: translateY(12px) scale(0.98); opacity: 0; } to { transform: none; opacity: 1; } }

.toast { position: fixed; top: 28px; left: 50%; transform: translateX(-50%) translateY(-20px) scale(0.95); background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; padding: 13px 24px; border-radius: 14px; font-weight: 700; box-shadow: 0 10px 30px rgba(105,125,55,0.45); opacity: 0; pointer-events: none; transition: opacity 0.3s, transform 0.3s; z-index: 999; }
.toast.show { opacity: 1; transform: translateX(-50%) translateY(0) scale(1); }
.spinner { display: inline-block; width: 14px; height: 14px; border: 2px solid rgba(166,200,95,0.3); border-top-color: #a6c85f; border-radius: 50%; animation: spin 0.7s linear infinite; vertical-align: -2px; }
@keyframes spin { to { transform: rotate(360deg); } }

@media (max-width: 900px) {
  .kpis { grid-template-columns: repeat(2, 1fr); }
  .row { grid-template-columns: minmax(150px, 1.3fr) 92px 92px 56px 130px; }
  .row .eta, .row.head span:nth-child(4) { display: none; }
  .logrow { grid-template-columns: 118px 1fr 120px 80px; }
  .logrow .op, .logrow.head span:nth-child(5) { display: none; }
  .grid { grid-template-columns: 1fr; }
  .fld.span2 { grid-column: span 1; }
}
</style>
