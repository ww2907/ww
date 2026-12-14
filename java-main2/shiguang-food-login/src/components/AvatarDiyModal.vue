<script setup>
import { ref, computed, watch } from 'vue'
import {
  DIY_GROUPS, DEFAULT_DIY, MOOD_PRESETS,
  normalizeDiy, randomDiy, buildAvatarDataUrl, buildOptionThumb, analyzeImageToDiy
} from '../utils/avatarDiy.js'

const props = defineProps({
  show: { type: Boolean, default: false },
  // 打开时的初始搭配（从头像/缓存反解得到）；为空则用默认
  config: { type: Object, default: null },
  account: { type: String, default: '' },
  // 当前头像是否为 DIY 形象（用于"仅形象"按钮文案）
  isAvatarDiy: { type: Boolean, default: false }
})
const emit = defineEmits(['close', 'apply', 'apply-as-avatar'])

const groups = DIY_GROUPS
const activeGroup = ref('skin')
const form = ref(normalizeDiy(props.config || DEFAULT_DIY))
const activeMood = ref('')

// 标签按使用逻辑归类，避免 12 个按钮挤成一团
const TAB_SECTIONS = [
  { label: '基础', keys: ['skin', 'face', 'hair', 'hairColor'] },
  { label: '五官', keys: ['eyebrow', 'eyes', 'nose', 'mouth', 'blush'] },
  { label: '装扮', keys: ['outfit', 'accessory', 'background'] }
]
const sections = computed(() =>
  TAB_SECTIONS.map((s) => ({
    label: s.label,
    tabs: s.keys.map((k) => groups.find((g) => g.key === k)).filter(Boolean)
  }))
)

// 实时预览：搭配一变，SVG data URL 立即重算
const previewUrl = computed(() => buildAvatarDataUrl(form.value))

// 当前分组及其选项（附带 __group 字段，便于模板回写）
const currentGroup = computed(() => groups.find((g) => g.key === activeGroup.value) || groups[0])
const currentGroupOptions = computed(() =>
  currentGroup.value.options.map((o) => ({ ...o, __group: currentGroup.value.key }))
)

// 当前搭配摘要，让"五官自由组合"一眼可见
const summary = computed(() => {
  const pick = (key) => {
    const g = groups.find((x) => x.key === key)
    const o = g && g.options.find((x) => x.value === form.value[key])
    return o ? o.label : ''
  }
  return [pick('face'), pick('eyes'), pick('mouth')].filter(Boolean).join(' · ')
})

// 颜色型分组用色块展示，其余用真实 SVG 缩略图
function isColorGroup(group) {
  return group && group.kind === 'color'
}

// 缩略图缓存：同一选项只生成一次
const thumbCache = new Map()
function thumbUrl(key, value) {
  const k = key + ':' + value
  if (!thumbCache.has(k)) thumbCache.set(k, buildOptionThumb(key, value))
  return thumbCache.get(k)
}

// 上传图片生成相似形象
const analyzing = ref(false)
const analyzeError = ref('')
const photoInput = ref(null)
async function onPhotoChange(e) {
  const file = e && e.target && e.target.files && e.target.files[0]
  if (!file) return
  analyzing.value = true
  analyzeError.value = ''
  try {
    form.value = await analyzeImageToDiy(file)
    activeGroup.value = 'skin'
    activeMood.value = ''
  } catch (err) {
    analyzeError.value = err.message || '生成失败，请换一张照片'
  } finally {
    analyzing.value = false
    if (e && e.target) e.target.value = ''
  }
}

// 一键心情：整套五官协调切换，之后仍可单项微调
function applyMood(preset) {
  form.value = { ...form.value, ...preset.cfg }
  activeMood.value = preset.key
}

// 每次打开都用传入配置重置，取消不影响已保存形象
watch(
  () => props.show,
  (v) => {
    if (v) {
      form.value = normalizeDiy(props.config || DEFAULT_DIY)
      activeGroup.value = 'skin'
      activeMood.value = ''
      analyzeError.value = ''
    }
  }
)

function pick(groupKey, value) {
  form.value = { ...form.value, [groupKey]: value }
  activeMood.value = ''
}
function randomize() {
  form.value = randomDiy()
  activeMood.value = ''
}
function reset() {
  form.value = { ...DEFAULT_DIY }
  activeMood.value = ''
}
/** 仅作为形象（横幅显示），不改头像 */
function apply() {
  const cfg = normalizeDiy(form.value)
  emit('apply', { avatar: buildAvatarDataUrl(cfg), config: cfg })
}
/** 设为头像（全站显示） */
function applyAsAvatar() {
  const cfg = normalizeDiy(form.value)
  emit('apply-as-avatar', { avatar: buildAvatarDataUrl(cfg), config: cfg })
}
</script>

<template>
  <transition name="diy-fade">
    <div v-if="show" class="diy-mask" @click.self="emit('close')">
      <transition name="diy-pop">
        <div class="diy-modal" v-if="show">
          <div class="diy-accent"></div>
          <button class="diy-close" @click="emit('close')" title="关闭">✕</button>

          <header class="diy-head">
            <h3 class="diy-title"><span class="diy-title-emoji">🎨</span> DIY 我的虚拟形象</h3>
            <p class="diy-sub">五官逐项自选 · 智能对齐不跑偏 · 千种搭配实时预览</p>
          </header>

          <div class="diy-body">
            <!-- 左侧实时预览 -->
            <div class="diy-preview-col">
              <div class="diy-preview-wrap">
                <div class="diy-preview-glow"></div>
                <div class="diy-preview">
                  <img :src="previewUrl" alt="形象预览" />
                </div>
              </div>
              <div class="diy-preview-tip">实时预览 · {{ summary }}</div>

              <!-- 一键心情：整套五官 -->
              <div class="diy-section-label">一键心情</div>
              <div class="diy-moods">
                <button
                  v-for="p in MOOD_PRESETS"
                  :key="p.key"
                  class="diy-mood"
                  :class="{ active: activeMood === p.key }"
                  :title="p.label"
                  @click="applyMood(p)"
                >
                  <span class="mood-emoji">{{ p.emoji }}</span>
                  <span class="mood-label">{{ p.label }}</span>
                </button>
              </div>

              <div class="diy-quick">
                <button class="diy-mini" @click="randomize">🎲 随机搭搭</button>
                <button class="diy-mini ghost" @click="reset">↺ 恢复默认</button>
              </div>

              <div class="diy-photo">
                <button class="diy-mini photo" :disabled="analyzing" @click="photoInput && photoInput.click()">
                  {{ analyzing ? '生成中…' : '📷 照片生成相似形象' }}
                </button>
                <input
                  ref="photoInput"
                  type="file"
                  accept="image/*"
                  class="diy-file"
                  @change="onPhotoChange"
                />
                <p class="diy-photo-tip">上传照片自动取色，再手动微调更贴合</p>
                <p v-if="analyzeError" class="diy-photo-err">{{ analyzeError }}</p>
              </div>
            </div>

            <!-- 右侧分组选项 -->
            <div class="diy-options">
              <div class="diy-tabs">
                <div v-for="sec in sections" :key="sec.label" class="diy-tab-section">
                  <span class="diy-tab-sec-label">{{ sec.label }}</span>
                  <div class="diy-tab-row">
                    <button
                      v-for="g in sec.tabs"
                      :key="g.key"
                      class="diy-tab"
                      :class="{ active: activeGroup === g.key }"
                      @click="activeGroup = g.key"
                    >
                      <span class="tab-icon">{{ g.icon }}</span>{{ g.label }}
                    </button>
                  </div>
                </div>
              </div>

              <div class="diy-options-panel">
                <div class="diy-panel-head">
                  <span class="panel-title">{{ currentGroup.icon }} {{ currentGroup.label }}</span>
                  <span class="panel-count">{{ currentGroupOptions.length }} 种可选</span>
                </div>
                <transition name="opt-swap" mode="out-in">
                  <div
                    :key="activeGroup"
                    class="diy-option-grid"
                    :class="{ 'is-color': isColorGroup(currentGroup) }"
                  >
                    <button
                      v-for="o in currentGroupOptions"
                      :key="o.value"
                      class="diy-option"
                      :class="{
                        active: form[o.__group] === o.value,
                        'color-opt': isColorGroup(currentGroup)
                      }"
                      :title="o.label"
                      @click="pick(o.__group, o.value)"
                    >
                      <template v-if="isColorGroup(currentGroup)">
                        <span class="swatch" :style="{ background: o.color }"></span>
                        <span class="opt-label">{{ o.label }}</span>
                      </template>
                      <template v-else>
                        <span class="thumb-box">
                          <img :src="thumbUrl(currentGroup.key, o.value)" :alt="o.label" />
                        </span>
                        <span class="opt-label">{{ o.label }}</span>
                      </template>
                      <span v-if="form[o.__group] === o.value" class="opt-check">✓</span>
                    </button>
                  </div>
                </transition>
              </div>
            </div>
          </div>

          <div class="diy-actions">
            <button class="diy-btn ghost" @click="emit('close')">取消</button>
            <button class="diy-btn outline" @click="apply">仅作为形象</button>
            <button class="diy-btn solid" @click="applyAsAvatar">设为我的头像</button>
          </div>
          <p class="diy-save-tip">「仅作为形象」只在个人主页横幅展示，不改你的头像；「设为我的头像」会同步到全站。</p>
        </div>
      </transition>
    </div>
  </transition>
</template>

<style scoped>
.diy-mask {
  position: fixed; inset: 0; z-index: 1100;
  background: rgba(50,58,32,0.52); backdrop-filter: blur(5px);
  display: flex; align-items: center; justify-content: center; padding: 16px;
}
.diy-modal {
  position: relative; width: 100%; max-width: 780px; max-height: 94vh; overflow: auto;
  background: #fff; border-radius: 24px; padding: 0 26px 22px;
  box-shadow: 0 24px 60px rgba(70,80,35,0.34);
}
.diy-modal::-webkit-scrollbar { width: 8px; }
.diy-modal::-webkit-scrollbar-thumb { background: #e8f0d0; border-radius: 8px; }
.diy-accent {
  position: absolute; top: 0; left: 0; right: 0; height: 5px;
  background: linear-gradient(90deg, var(--teal), var(--cyan), var(--mint));
  border-radius: 24px 24px 0 0;
}
.diy-close {
  position: absolute; top: 18px; right: 18px;
  width: 30px; height: 30px; border: none; border-radius: 50%;
  background: rgba(0,0,0,0.06); color: var(--muted); cursor: pointer; font-size: 14px;
  transition: all 0.15s;
}
.diy-close:hover { background: rgba(0,0,0,0.12); transform: rotate(90deg); }

.diy-head { padding: 22px 0 16px; }
.diy-title { font-size: 20px; font-weight: 900; color: var(--deep); display: flex; align-items: center; gap: 8px; }
.diy-title-emoji { font-size: 22px; }
.diy-sub { font-size: 12px; color: var(--muted); margin-top: 5px; }

.diy-body { display: flex; gap: 24px; }

/* ---------- 左侧预览 ---------- */
.diy-preview-col { flex: 0 0 214px; display: flex; flex-direction: column; align-items: center; }
.diy-preview-wrap { position: relative; width: 196px; height: 196px; }
.diy-preview-glow {
  position: absolute; inset: -10px; border-radius: 34px;
  background: linear-gradient(135deg, rgba(134,172,62,0.28), rgba(166,200,95,0.18));
  filter: blur(14px); animation: glowPulse 3.2s ease-in-out infinite;
}
@keyframes glowPulse { 0%,100% { opacity: 0.7; } 50% { opacity: 1; } }
.diy-preview {
  position: relative; width: 196px; height: 196px; border-radius: 26px; overflow: hidden;
  box-shadow: 0 14px 30px rgba(105,125,55,0.26);
  border: 4px solid #fff; background: #f4f6e8;
}
.diy-preview img { width: 100%; height: 100%; display: block; }
.diy-preview-tip { font-size: 11.5px; color: var(--muted); margin-top: 12px; text-align: center; line-height: 1.5; }

.diy-section-label {
  width: 100%; text-align: center; font-size: 11px; font-weight: 800;
  color: var(--teal); margin: 16px 0 7px; letter-spacing: 1px;
}
.diy-moods { display: grid; grid-template-columns: repeat(3, 1fr); gap: 6px; width: 100%; }
.diy-mood {
  border: 1px solid var(--line); background: #fff; border-radius: 10px;
  padding: 6px 2px 5px; cursor: pointer; font-family: inherit;
  display: flex; flex-direction: column; align-items: center; gap: 2px;
  transition: all 0.15s;
}
.diy-mood:hover { border-color: var(--teal); background: rgba(134,172,62,0.06); transform: translateY(-1px); }
.diy-mood.active {
  border-color: var(--teal); background: rgba(134,172,62,0.13);
  box-shadow: 0 0 0 2px rgba(134,172,62,0.18);
}
.mood-emoji { font-size: 19px; line-height: 1; }
.mood-label { font-size: 10px; font-weight: 700; color: var(--muted); }
.diy-mood.active .mood-label { color: var(--deep); }

.diy-quick { display: flex; gap: 8px; margin-top: 12px; width: 100%; }
.diy-quick .diy-mini { flex: 1; padding: 8px 4px; white-space: nowrap; }
.diy-mini {
  border: 1px solid var(--teal); background: rgba(134,172,62,0.08); color: var(--deep);
  font-weight: 800; font-size: 11.5px; font-family: inherit;
  padding: 8px 12px; border-radius: 10px; cursor: pointer; transition: all 0.15s;
}
.diy-mini:hover:not(:disabled) { background: rgba(134,172,62,0.18); }
.diy-mini:disabled { opacity: 0.6; cursor: default; }
.diy-mini.ghost { border-color: var(--line); background: #fff; color: var(--muted); }
.diy-mini.ghost:hover { background: rgba(0,0,0,0.04); }

.diy-photo { width: 100%; margin-top: 10px; text-align: center; }
.diy-mini.photo { width: 100%; border-color: var(--cyan); }
.diy-file { display: none; }
.diy-photo-tip { font-size: 10.5px; color: var(--tertiary, #98a17e); margin-top: 6px; line-height: 1.4; }
.diy-photo-err { font-size: 11px; color: #d14343; margin-top: 6px; }

/* ---------- 右侧选项 ---------- */
.diy-options { flex: 1; min-width: 0; }
.diy-tabs {
  background: #f8faf0; border: 1px solid var(--line); border-radius: 14px;
  padding: 10px 12px; margin-bottom: 12px;
}
.diy-tab-section + .diy-tab-section { margin-top: 8px; padding-top: 8px; border-top: 1px dashed var(--line); }
.diy-tab-sec-label {
  display: inline-block; width: 34px; font-size: 10.5px; font-weight: 900;
  color: var(--tertiary, #98a17e); vertical-align: middle; letter-spacing: 1px;
}
.diy-tab-row { display: inline-flex; flex-wrap: wrap; gap: 6px; vertical-align: middle; }
.diy-tab {
  border: 1px solid var(--line); background: #fff; color: var(--muted);
  font-weight: 800; font-size: 11.5px; font-family: inherit;
  padding: 6px 10px; border-radius: 999px; cursor: pointer; transition: all 0.15s;
  display: inline-flex; align-items: center; gap: 3px;
}
.diy-tab:hover { background: rgba(134,172,62,0.08); border-color: var(--teal); }
.diy-tab.active {
  border-color: var(--teal); color: #fff;
  background: linear-gradient(135deg, var(--teal), var(--cyan));
  box-shadow: 0 4px 10px rgba(134,172,62,0.28);
}
.tab-icon { font-size: 12px; }

.diy-options-panel {
  background: #fafbf2; border: 1px solid var(--line); border-radius: 14px; padding: 14px;
  min-height: 218px;
}
.diy-panel-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; }
.panel-title { font-size: 13px; font-weight: 900; color: var(--deep); }
.panel-count {
  font-size: 10.5px; font-weight: 700; color: var(--muted);
  background: rgba(134,172,62,0.09); padding: 3px 9px; border-radius: 999px;
}

.diy-option-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 9px; }
.diy-option {
  position: relative; border: 1px solid var(--line); background: #fff; border-radius: 12px;
  padding: 7px 5px 8px; cursor: pointer; font-family: inherit;
  display: flex; flex-direction: column; align-items: center; gap: 5px;
  transition: all 0.15s; min-height: 78px;
}
.diy-option:hover { border-color: var(--teal); background: rgba(134,172,62,0.05); transform: translateY(-2px); box-shadow: 0 5px 12px rgba(105,125,55,0.12); }
.diy-option.active {
  border-color: var(--teal); box-shadow: 0 0 0 2px rgba(134,172,62,0.26);
  background: rgba(134,172,62,0.10);
}
.diy-option.is-color, .diy-option.color-opt { min-height: 68px; justify-content: center; }
.diy-option .swatch {
  display: block; width: 30px; height: 30px; border-radius: 50%;
  border: 2px solid rgba(0,0,0,0.08); box-shadow: inset 0 1px 2px rgba(0,0,0,0.08);
}
.thumb-box {
  display: block; width: 100%; height: 44px; border-radius: 8px; overflow: hidden;
  background: linear-gradient(135deg, #f6faea, #e8f6f2);
  display: flex; align-items: center; justify-content: center;
}
.thumb-box img { width: 100%; height: 100%; object-fit: contain; display: block; }
.diy-option .opt-label { font-size: 10.5px; color: var(--muted); font-weight: 700; line-height: 1.2; text-align: center; }
.diy-option.active .opt-label { color: var(--deep); }
.opt-check {
  position: absolute; top: 4px; right: 5px; width: 15px; height: 15px;
  border-radius: 50%; background: var(--teal); color: #fff;
  font-size: 10px; font-weight: 900; line-height: 15px; text-align: center;
}

/* ---------- 底部操作 ---------- */
.diy-actions { display: flex; gap: 10px; margin-top: 20px; }
.diy-btn {
  flex: 1; border: none; cursor: pointer; padding: 12px 0; border-radius: 14px;
  font-size: 14px; font-weight: 800; font-family: inherit; transition: transform 0.15s, box-shadow 0.15s;
}
.diy-btn.ghost { background: rgba(0,0,0,0.05); color: var(--muted); }
.diy-btn.ghost:hover { background: rgba(0,0,0,0.1); }
.diy-btn.outline { background: #fff; color: var(--teal); border: 1px solid var(--teal); }
.diy-btn.outline:hover { background: rgba(134,172,62,0.08); }
.diy-btn.solid { background: linear-gradient(135deg, var(--teal), var(--cyan)); color: #fff; box-shadow: 0 8px 18px rgba(105,125,55,0.4); }
.diy-btn.solid:hover { transform: translateY(-1px); box-shadow: 0 11px 22px rgba(105,125,55,0.48); }
.diy-save-tip { font-size: 11px; color: var(--tertiary, #98a17e); margin-top: 10px; line-height: 1.5; text-align: center; }

/* ---------- 动画 ---------- */
.diy-fade-enter-active, .diy-fade-leave-active { transition: opacity 0.25s ease; }
.diy-fade-enter-from, .diy-fade-leave-to { opacity: 0; }
.diy-pop-enter-active, .diy-pop-leave-active { transition: transform 0.28s cubic-bezier(0.2, 0.8, 0.2, 1); }
.diy-pop-enter-from, .diy-pop-leave-to { transform: scale(0.94) translateY(10px); }
.opt-swap-enter-active, .opt-swap-leave-active { transition: opacity 0.16s ease, transform 0.16s ease; }
.opt-swap-enter-from { opacity: 0; transform: translateY(6px); }
.opt-swap-leave-to { opacity: 0; transform: translateY(-6px); }

@media (max-width: 720px) {
  .diy-modal { padding: 0 16px 18px; }
  .diy-body { flex-direction: column; align-items: center; }
  .diy-preview-col { flex: none; width: 100%; }
  .diy-options { width: 100%; }
  .diy-option-grid { grid-template-columns: repeat(4, 1fr); }
  .diy-actions { flex-wrap: wrap; }
  .diy-tab-sec-label { display: block; width: auto; margin-bottom: 4px; }
}
@media (max-width: 400px) {
  .diy-option-grid { grid-template-columns: repeat(3, 1fr); }
}
</style>
