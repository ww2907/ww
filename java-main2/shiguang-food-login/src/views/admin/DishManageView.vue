<script setup>
/**
 * 后台 · 菜品管理
 *
 * 数据源就是前台菜单同一张 dish 表，因此这里改的名称 / 图片 / 价格 / 上下架
 * 会立刻反映到顾客端店铺页，不需要额外同步。
 *
 * 交互拆分：
 *   - 列表：缩略图 + 关键字段一眼可见，上架开关和价格支持就地快速改（改完即存）；
 *   - 编辑器弹窗：名称、图片、价格、分类、描述、排序、上架一次改全，新增也走这里；
 *   - 删除：二次确认，避免误点。
 */
import { ref, onMounted, onUnmounted, computed, watch } from 'vue'
import {
  listCategories, saveCategory, removeCategory,
  listDishes, saveDish, removeDish, listRestaurantOptions
} from '../../api/admin.js'
import { dishImage } from '../../utils/images.js'
import ImageUploader from '../../components/ImageUploader.vue'

const categories = ref([])
const dishes = ref([])
const restaurants = ref([])
const storeId = ref(0)
const loading = ref(false)
const keyword = ref('')
const toastMsg = ref('')
const toastShow = ref(false)
let toastTimer = null

// ---------- 编辑器状态 ----------
const editorOpen = ref(false)
const editorMode = ref('create')       // create | edit
const editingId = ref(null)
const form = ref(emptyForm())
const saving = ref(false)
const formErr = ref('')

// ---------- 删除确认 ----------
const confirmOpen = ref(false)
const confirmTarget = ref(null)

const catName = computed(() => {
  const m = {}
  categories.value.forEach((c) => (m[c.id] = c.name))
  return m
})

const filtered = computed(() => {
  const kw = keyword.value.trim().toLowerCase()
  if (!kw) return dishes.value
  return dishes.value.filter((d) => {
    const text = `${d.name || ''} ${d.description || ''} ${catName.value[d.categoryId] || ''}`.toLowerCase()
    return text.includes(kw)
  })
})

const stats = computed(() => {
  const list = dishes.value
  const onSale = list.filter((d) => Number(d.enabled) === 1).length
  const prices = list.map((d) => Number(d.price) || 0)
  const avg = prices.length ? prices.reduce((a, b) => a + b, 0) / prices.length : 0
  return { total: list.length, onSale, offSale: list.length - onSale, avg }
})

function showToast(msg) {
  toastMsg.value = msg
  toastShow.value = true
  clearTimeout(toastTimer)
  toastTimer = setTimeout(() => (toastShow.value = false), 2200)
}

function emptyForm() {
  return {
    id: null,
    name: '',
    price: 0,
    emoji: '',
    image: '',
    categoryId: categories.value[0]?.id || 0,
    description: '',
    sort: 0,
    enabled: 1
  }
}

async function loadDishes() {
  loading.value = true
  try {
    dishes.value = await listDishes(storeId.value)
  } catch (e) {
    showToast(e.message || '加载失败')
  } finally {
    loading.value = false
  }
}

onMounted(async () => {
  loading.value = true
  try {
    const [c, r] = await Promise.all([listCategories(), listRestaurantOptions()])
    categories.value = c
    restaurants.value = r
    storeId.value = r.length ? r[0].id : 0
    await loadDishes()
  } catch (e) {
    showToast(e.message || '加载失败')
  } finally {
    loading.value = false
  }
})

watch(storeId, async (id) => {
  if (!id && id !== 0) return
  await loadDishes()
})

onUnmounted(() => clearTimeout(toastTimer))

// ---------- 分类 ----------
async function addCategory() {
  try {
    await saveCategory({ name: '新分类', parentId: 0, sortOrder: categories.value.length + 1 })
    categories.value = await listCategories()
    showToast('已新增分类')
  } catch (e) { showToast(e.message) }
}
async function updCategory(c) {
  try { await saveCategory(c); showToast('分类已保存') } catch (e) { showToast(e.message) }
}
async function delCategory(id) {
  try {
    await removeCategory(id)
    categories.value = await listCategories()
    showToast('分类已删除')
  } catch (e) { showToast(e.message) }
}

// ---------- 新增 / 编辑 ----------
function openCreate() {
  editorMode.value = 'create'
  editingId.value = null
  form.value = emptyForm()
  form.value.sort = dishes.value.length + 1
  form.value.categoryId = categories.value[0]?.id || 0
  formErr.value = ''
  editorOpen.value = true
}

function openEdit(d) {
  editorMode.value = 'edit'
  editingId.value = d.id
  form.value = {
    id: d.id,
    name: d.name || '',
    price: Number(d.price) || 0,
    emoji: d.emoji || '',
    image: d.image || '',
    categoryId: d.categoryId || 0,
    description: d.description || '',
    sort: d.sort == null ? 0 : d.sort,
    enabled: Number(d.enabled) === 0 ? 0 : 1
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
  if (!name) {
    formErr.value = '菜品名称不能为空'
    return
  }
  if (name.length > 32) {
    formErr.value = '菜品名称最多 32 个字'
    return
  }
  const price = Number(form.value.price)
  if (!Number.isFinite(price) || price < 0) {
    formErr.value = '价格必须是 0 或正数'
    return
  }
  if (price > 99999) {
    formErr.value = '价格超出合理范围'
    return
  }

  saving.value = true
  formErr.value = ''
  try {
    await saveDish({
      id: form.value.id || undefined,
      restaurantId: storeId.value,
      name,
      price,
      emoji: form.value.emoji || '',
      image: form.value.image || '',
      categoryId: form.value.categoryId || null,
      description: form.value.description || '',
      sort: Number(form.value.sort) || 0,
      enabled: Number(form.value.enabled) === 0 ? 0 : 1
    })
    editorOpen.value = false
    await loadDishes()
    showToast(editorMode.value === 'create' ? '菜品已新增' : '菜品已保存')
  } catch (e) {
    formErr.value = e.message || '保存失败'
  } finally {
    saving.value = false
  }
}

// ---------- 就地开关：上架 / 下架 ----------
async function toggleEnabled(d) {
  const next = Number(d.enabled) === 1 ? 0 : 1
  const prev = d.enabled
  d.enabled = next
  try {
    await saveDish({ ...d, enabled: next, restaurantId: storeId.value })
    showToast(next === 1 ? `「${d.name}」已上架` : `「${d.name}」已下架`)
  } catch (e) {
    d.enabled = prev
    showToast(e.message || '操作失败')
  }
}

// ---------- 删除 ----------
function askDelete(d) {
  confirmTarget.value = d
  confirmOpen.value = true
}
async function doDelete() {
  const d = confirmTarget.value
  if (!d) return
  try {
    await removeDish(d.id)
    confirmOpen.value = false
    confirmTarget.value = null
    await loadDishes()
    showToast(`「${d.name}」已删除`)
  } catch (e) {
    showToast(e.message || '删除失败')
  }
}

function money(v) {
  return '¥' + (Number(v) || 0).toFixed(2)
}
</script>

<template>
  <div class="page">
    <div class="page-head">
      <div>
        <h1>🍱 菜品管理</h1>
        <p>这里的名称、图片、价格和上下架状态，与顾客端店铺菜单是同一份数据 —— 改完刷新前台即可看到。</p>
      </div>
      <div class="head-tools">
        <label class="store-pick">
          <span>店铺</span>
          <select v-model.number="storeId">
            <option v-for="r in restaurants" :key="r.id" :value="r.id">{{ r.name }}</option>
          </select>
        </label>
        <button class="add" @click="openCreate">+ 新增菜品</button>
      </div>
    </div>

    <!-- 概览 -->
    <section class="kpis">
      <div class="kpi"><span class="num">{{ stats.total }}</span><span class="lab">菜品总数</span></div>
      <div class="kpi accent"><span class="num">{{ stats.onSale }}</span><span class="lab">已上架</span></div>
      <div class="kpi"><span class="num">{{ stats.offSale }}</span><span class="lab">已下架</span></div>
      <div class="kpi"><span class="num">{{ money(stats.avg) }}</span><span class="lab">平均价格</span></div>
    </section>

    <div v-if="loading" class="state"><span class="spinner"></span> 加载中…</div>

    <div v-else class="stack">
      <!-- 菜品列表 -->
      <section class="card">
        <div class="card-head">
          <h2>🍜 菜品（{{ filtered.length }} / {{ dishes.length }}）</h2>
          <input v-model="keyword" class="search" type="search" placeholder="搜菜名 / 描述 / 分类…" />
        </div>

        <div class="dish-head row-grid">
          <span>图片</span><span>菜品</span><span>价格</span><span>分类</span><span>排序</span><span>上架</span><span class="ta-r">操作</span>
        </div>

        <div v-if="!filtered.length" class="empty">
          {{ dishes.length ? '没有匹配的菜品，换个关键词试试。' : '这家店还没有菜品，点右上角「新增菜品」开始添加。' }}
        </div>

        <div v-for="d in filtered" :key="d.id" class="dish-row row-grid" :class="{ off: Number(d.enabled) === 0 }">
          <div class="thumb" @click="openEdit(d)">
            <img :src="dishImage(d)" :alt="d.name" loading="lazy" />
          </div>

          <div class="nm">
            <strong>{{ d.name }}</strong>
            <small>{{ d.description || '暂无描述' }}</small>
          </div>

          <div class="price">{{ money(d.price) }}</div>
          <div class="cat">{{ catName[d.categoryId] || d.categoryName || '未分类' }}</div>
          <div class="sort">{{ d.sort == null ? 0 : d.sort }}</div>

          <div class="sw-cell">
            <label class="sw" :title="Number(d.enabled) === 1 ? '点击下架' : '点击上架'">
              <input type="checkbox" :checked="Number(d.enabled) === 1" @change="toggleEnabled(d)" />
              <span></span>
            </label>
          </div>

          <div class="acts">
            <button class="edit" @click="openEdit(d)">编辑</button>
            <button class="del" @click="askDelete(d)">删除</button>
          </div>
        </div>
      </section>

      <!-- 分类 -->
      <section class="card">
        <div class="card-head">
          <h2>📂 分类</h2>
          <button class="add sm" @click="addCategory">+ 新增分类</button>
        </div>
        <div class="cat-rows">
          <div class="cat-row head"><span>名称</span><span>父分类</span><span>排序</span><span></span></div>
          <div class="cat-row" v-for="c in categories" :key="c.id">
            <input v-model="c.name" @change="updCategory(c)" />
            <select v-model.number="c.parentId" @change="updCategory(c)">
              <option :value="0">顶级（美食）</option>
              <option v-for="p in categories.filter((x) => x.id !== c.id)" :key="p.id" :value="p.id">{{ p.name }}</option>
            </select>
            <input class="num" type="number" v-model.number="c.sortOrder" @change="updCategory(c)" />
            <button class="del" @click="delCategory(c.id)">删除</button>
          </div>
        </div>
      </section>
    </div>

    <!-- ============ 编辑器 + 删除确认 ============ -->
    <!-- Teleport 到 body：页面根节点带入场动画的 transform，会把 fixed 弹窗的定位基准改成整个页面 -->
    <Teleport to="body">
      <transition name="mask">
        <div v-if="editorOpen" class="overlay" @click.self="closeEditor">
          <div class="modal">
          <header class="modal-head">
            <div>
              <h3>{{ editorMode === 'create' ? '新增菜品' : '编辑菜品' }}</h3>
              <small>{{ restaurants.find((r) => r.id === storeId)?.name || '当前店铺' }}</small>
            </div>
            <button class="x" @click="closeEditor" aria-label="关闭">✕</button>
          </header>

          <div class="modal-body">
            <div class="img-block">
              <ImageUploader
                v-model="form.image"
                kind="dish"
                :fallback="dishImage(form)"
                :size="108"
              />
            </div>

            <div class="grid">
              <label class="fld span2">
                <span class="lab">菜品名称 <i>*</i></span>
                <input v-model="form.name" maxlength="32" placeholder="如：招牌牛肉面" />
              </label>

              <label class="fld">
                <span class="lab">价格（元）</span>
                <input v-model.number="form.price" type="number" min="0" step="0.5" placeholder="0.00" />
              </label>

              <label class="fld">
                <span class="lab">分类</span>
                <select v-model.number="form.categoryId">
                  <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option>
                </select>
              </label>

              <label class="fld">
                <span class="lab">排序（越小越靠前）</span>
                <input v-model.number="form.sort" type="number" min="0" step="1" />
              </label>

              <label class="fld">
                <span class="lab">图标 emoji（无图片时兜底）</span>
                <input v-model="form.emoji" maxlength="4" placeholder="🍜" />
              </label>

              <label class="fld span2">
                <span class="lab">描述</span>
                <textarea v-model="form.description" rows="2" maxlength="200" placeholder="一句话介绍这道菜，前台菜单会展示"></textarea>
              </label>

              <div class="fld switch-fld">
                <span class="lab">上架状态</span>
                <label class="sw big">
                  <input type="checkbox" v-model="form.enabled" :true-value="1" :false-value="0" />
                  <span></span>
                </label>
                <em>{{ Number(form.enabled) === 1 ? '顾客可见' : '仅后台可见' }}</em>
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
            <h3>确认删除菜品？</h3>
            <p>
              即将删除 <b>「{{ confirmTarget?.name }}」</b>，顾客端菜单会同步消失，且无法撤销。
              如果只是暂时不想卖，建议改用「下架」。
            </p>
            <div class="modal-foot">
              <button class="btn ghost" @click="confirmOpen = false">取消</button>
              <button class="btn danger" @click="doDelete">确认删除</button>
            </div>
          </div>
        </div>
      </transition>
    </Teleport>

    <div class="toast" :class="{ show: toastShow }">{{ toastMsg }}</div>
  </div>
</template>

<style scoped>
.page { max-width: 1080px; animation: adIn 0.4s ease both; }
.page-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.page-head h1 { font-size: 22px; font-weight: 900; color: #3d4a28; position: relative; padding-left: 14px; }
.page-head h1::before { content: ""; position: absolute; left: 0; top: 4px; bottom: 4px; width: 5px; border-radius: 4px; background: linear-gradient(180deg, #86ac3e, #a6c85f); }
.page-head p { margin-top: 6px; font-size: 13px; color: #8b956c; line-height: 1.6; max-width: 620px; }
.head-tools { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.store-pick { display: flex; align-items: center; gap: 8px; font-size: 12px; font-weight: 700; color: #8b956c; }
.store-pick select { padding: 9px 12px; border: 1.5px solid #e6ead3; border-radius: 10px; background: #f7f9ec; font-size: 13px; max-width: 200px; }
.add { border: none; background: linear-gradient(135deg, #86ac3e, #a6c85f); color: #fff; border-radius: 10px; padding: 9px 16px; font-weight: 800; font-size: 13px; cursor: pointer; box-shadow: 0 6px 16px rgba(105,125,55,0.28); }
.add:hover { transform: translateY(-1px); }
.add.sm { padding: 7px 12px; font-size: 12px; }

.kpis { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin: 16px 0 18px; }
.kpi { background: #fff; border: 1px solid #eff1de; border-radius: 16px; padding: 14px 16px; display: flex; flex-direction: column; gap: 4px; box-shadow: 0 8px 22px rgba(63,74,44,0.05); }
.kpi .num { font-size: 20px; font-weight: 900; color: #3d4a28; }
.kpi .lab { font-size: 11px; color: #8b956c; font-weight: 700; }
.kpi.accent { background: linear-gradient(135deg, #f2f9e6, #f8fdf0); border-color: #e0ebc2; }
.kpi.accent .num { color: #6f9433; }

.state { text-align: center; padding: 40px; color: #8b956c; }
.stack { display: flex; flex-direction: column; gap: 18px; }
.card { background: #fff; border-radius: 20px; padding: 18px; box-shadow: 0 10px 30px rgba(63,74,44,0.07); border: 1px solid #eff1de; }
.card-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-bottom: 14px; flex-wrap: wrap; }
.card-head h2 { font-size: 16px; font-weight: 800; color: #3d4a28; }
.search { width: 230px; padding: 9px 12px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 13px; background: #f7f9ec; }
.search:focus { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); outline: none; }

.row-grid { display: grid; grid-template-columns: 68px minmax(160px, 1fr) 88px 92px 64px 56px 128px; align-items: center; gap: 10px; }
.dish-head { font-size: 11px; color: #9aa482; font-weight: 800; padding: 0 8px 8px; }
.ta-r { text-align: right; }
.dish-row { padding: 8px; border-radius: 14px; transition: background 0.15s; }
.dish-row:hover { background: #f8faf0; }
.dish-row.off { opacity: 0.72; }
.thumb { width: 64px; height: 52px; border-radius: 12px; overflow: hidden; background: #f5f7e9; cursor: pointer; }
.thumb img { width: 100%; height: 100%; object-fit: cover; display: block; transition: transform 0.25s; }
.thumb:hover img { transform: scale(1.06); }
.nm { display: flex; flex-direction: column; min-width: 0; gap: 2px; }
.nm strong { font-size: 13.5px; color: #3d4a28; font-weight: 800; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.nm small { font-size: 11px; color: #9aa482; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.price { font-size: 13px; font-weight: 800; color: #6f9433; }
.cat { font-size: 12px; color: #6b7550; }
.sort { font-size: 12px; color: #9aa482; text-align: center; }
.sw-cell { display: flex; justify-content: center; }
.sw input { display: none; }
.sw span { display: block; width: 38px; height: 22px; border-radius: 20px; background: #e3e8d2; position: relative; cursor: pointer; transition: background 0.2s; }
.sw span::after { content: ""; position: absolute; top: 3px; left: 3px; width: 16px; height: 16px; border-radius: 50%; background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,0.2); transition: transform 0.2s; }
.sw input:checked + span { background: linear-gradient(135deg, #86ac3e, #a6c85f); }
.sw input:checked + span::after { transform: translateX(16px); }
.sw.big span { width: 44px; height: 26px; }
.sw.big span::after { width: 20px; height: 20px; }
.sw.big input:checked + span::after { transform: translateX(18px); }

.acts { display: flex; gap: 6px; justify-content: flex-end; }
.acts .edit { border: 1.5px solid #d8e3b4; background: #fff; color: #6f9433; border-radius: 9px; padding: 7px 12px; font-size: 12px; font-weight: 700; cursor: pointer; }
.acts .edit:hover { background: #f4f9e6; }
.acts .del { border: 1px solid #f0c9c0; background: #fff4f1; color: #d9533c; border-radius: 9px; padding: 7px 10px; font-size: 12px; cursor: pointer; }
.acts .del:hover { background: #ffe6e0; }
.empty { text-align: center; color: #9aa482; font-size: 13px; padding: 26px 0 12px; }

.cat-rows { display: flex; flex-direction: column; gap: 8px; }
.cat-row { display: grid; grid-template-columns: 1fr 140px 80px 60px; align-items: center; gap: 8px; }
.cat-row.head { font-size: 11px; color: #9aa482; font-weight: 800; padding: 0 4px; }
.cat-row input, .cat-row select { width: 100%; padding: 8px 10px; border: 1.5px solid #e6ead3; border-radius: 10px; font-size: 13px; background: #f7f9ec; }
.cat-row input:focus, .cat-row select:focus { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); outline: none; }
.cat-row .num { text-align: center; }
.cat-row .del { border: 1px solid #f0c9c0; background: #fff4f1; color: #d9533c; border-radius: 8px; padding: 8px 0; font-size: 12px; cursor: pointer; }

/* ---------- 弹窗 ---------- */
.overlay { position: fixed; inset: 0; background: rgba(45,55,30,0.38); backdrop-filter: blur(3px); display: grid; place-items: center; z-index: 900; padding: 20px; }
.modal { width: min(640px, 100%); max-height: 88vh; overflow: auto; background: #fff; border-radius: 22px; box-shadow: 0 30px 70px rgba(45,55,30,0.28); animation: pop 0.22s ease both; }
.modal-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 20px 22px 12px; border-bottom: 1px solid #f2f4e8; position: sticky; top: 0; background: #fff; border-radius: 22px 22px 0 0; z-index: 2; }
.modal-head h3 { font-size: 17px; font-weight: 900; color: #3d4a28; }
.modal-head small { font-size: 11px; color: #9aa482; }
.x { border: none; background: #f5f7e9; color: #8b956c; width: 30px; height: 30px; border-radius: 9px; cursor: pointer; font-size: 13px; }
.x:hover { background: #eef1de; }
.modal-body { padding: 18px 22px 4px; }
.img-block { margin-bottom: 16px; }
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
.fld { display: flex; flex-direction: column; gap: 6px; }
.fld.span2 { grid-column: span 2; }
.fld .lab { font-size: 12px; font-weight: 800; color: #5d6b3c; }
.fld .lab i { color: #d9533c; font-style: normal; }
.fld input, .fld select, .fld textarea { width: 100%; padding: 10px 12px; border: 1.5px solid #e6ead3; border-radius: 11px; font-size: 13px; background: #f9fbf1; color: #3d4a28; font-family: inherit; }
.fld input:focus, .fld select:focus, .fld textarea:focus { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.16); outline: none; }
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
.modal.confirm { width: min(420px, 100%); padding: 24px 24px 8px; }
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
  .row-grid { grid-template-columns: 56px minmax(120px, 1fr) 74px 56px 108px; }
  .dish-head span:nth-child(4), .dish-head span:nth-child(5),
  .dish-row .cat, .dish-row .sort { display: none; }
  .grid { grid-template-columns: 1fr; }
  .fld.span2 { grid-column: span 1; }
}
</style>
