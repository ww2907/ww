<script setup>
import { ref, computed, watch } from 'vue'
import { DIY_GROUPS, DEFAULT_DIY, normalizeDiy, randomDiy, buildAvatarDataUrl, analyzeImageToDiy } from '../utils/avatarDiy.js'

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

// 实时预览：搭配一变，SVG data URL 立即重算
const previewUrl = computed(() => buildAvatarDataUrl(form.value))

// 当前分组及其选项（附带 group 字段，便于模板回写）
const currentGroup = computed(() => groups.find((g) => g.key === activeGroup.value) || groups[0])
const currentGroupOptions = computed(() =>
  currentGroup.value.options.map((o) => ({ ...o, __group: currentGroup.value.key }))
)

// 颜色型分组（肤色/发色/衣服/背景）用色块展示，其余用文字
const COLOR_GROUPS = ['skin', 'hairColor', 'outfit', 'background']
function isColorGroup(key) {
  return COLOR_GROUPS.indexOf(key) !== -1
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
    const cfg = await analyzeImageToDiy(file)
    form.value = cfg
    activeGroup.value = 'skin'
  } catch (err) {
    analyzeError.value = err.message || '生成失败，请换一张照片'
  } finally {
    analyzing.value = false
    if (e && e.target) e.target.value = ''
  }
}

// 每次打开都用传入配置重置，取消不影响已保存形象
watch(
  () => props.show,
  (v) => {
    if (v) {
      form.value = normalizeDiy(props.config || DEFAULT_DIY)
      activeGroup.value = 'skin'
      analyzeError.value = ''
    }
  }
)

function pick(groupKey, value) {
  form.value = { ...form.value, [groupKey]: value }
}
function randomize() {
  form.value = randomDiy()
}
function reset() {
  form.value = { ...DEFAULT_DIY }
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
          <button class="diy-close" @click="emit('close')" title="关闭">✕</button>
          <h3 class="diy-title">🎨 DIY 我的虚拟形象</h3>
          <p class="diy-sub">肤色、脸型、发型、眼睛、配饰、衣服随心搭，实时预览</p>

          <div class="diy-body">
            <!-- 左侧实时预览 -->
            <div class="diy-preview-col">
              <div class="diy-preview">
                <img :src="previewUrl" alt="形象预览" />
              </div>
              <div class="diy-preview-tip">实时预览，满意再保存 ✨</div>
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
                <p class="diy-photo-tip">上传照片自动取色生成，再手动微调更贴合</p>
                <p v-if="analyzeError" class="diy-photo-err">{{ analyzeError }}</p>
              </div>
            </div>

            <!-- 右侧分组选项 -->
            <div class="diy-options">
              <div class="diy-tabs">
                <button
                  v-for="g in groups"
                  :key="g.key"
                  class="diy-tab"
                  :class="{ active: activeGroup === g.key }"
                  @click="activeGroup = g.key"
                >{{ g.label }}</button>
              </div>
              <div class="diy-options-panel">
                <div class="diy-option-grid" :class="{ 'is-color': isColorGroup(activeGroup) }">
                  <button
                    v-for="o in currentGroupOptions"
                    :key="o.value"
                    class="diy-option"
                    :class="{
                      active: form[o.__group] === o.value,
                      'color-opt': isColorGroup(activeGroup)
                    }"
                    :title="o.label"
                    @click="pick(o.__group, o.value)"
                  >
                    <template v-if="isColorGroup(activeGroup)">
                      <span class="swatch" :style="{ background: o.color }"></span>
                      <span class="opt-label">{{ o.label }}</span>
                    </template>
                    <template v-else>
                      <span class="opt-text">{{ o.label }}</span>
                    </template>
                  </button>
                </div>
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
  background: rgba(6, 50, 46, 0.5); backdrop-filter: blur(4px);
  display: flex; align-items: center; justify-content: center; padding: 16px;
}
.diy-modal {
  position: relative; width: 100%; max-width: 680px; max-height: 92vh; overflow: auto;
  background: #fff; border-radius: 22px; padding: 24px;
  box-shadow: 0 18px 50px rgba(0, 80, 70, 0.32);
}
.diy-close {
  position: absolute; top: 14px; right: 14px;
  width: 30px; height: 30px; border: none; border-radius: 50%;
  background: rgba(0,0,0,0.06); color: var(--muted); cursor: pointer; font-size: 14px;
}
.diy-close:hover { background: rgba(0,0,0,0.12); }
.diy-title { font-size: 19px; font-weight: 900; color: var(--deep); }
.diy-sub { font-size: 12px; color: var(--muted); margin-top: 4px; margin-bottom: 18px; }

.diy-body { display: flex; gap: 22px; }
.diy-preview-col { flex: 0 0 210px; display: flex; flex-direction: column; align-items: center; }
.diy-preview {
  width: 200px; height: 200px; border-radius: 24px; overflow: hidden;
  box-shadow: 0 12px 28px rgba(0,150,136,0.22);
  border: 4px solid #fff; background: #eef7f5;
}
.diy-preview img { width: 100%; height: 100%; display: block; }
.diy-preview-tip { font-size: 12px; color: var(--muted); margin-top: 10px; }
.diy-quick { display: flex; gap: 8px; margin-top: 14px; }
.diy-mini {
  border: 1px solid var(--teal); background: rgba(0,184,148,0.08); color: var(--deep);
  font-weight: 800; font-size: 12px; font-family: inherit;
  padding: 8px 12px; border-radius: 10px; cursor: pointer;
}
.diy-mini:hover:not(:disabled) { background: rgba(0,184,148,0.18); }
.diy-mini:disabled { opacity: 0.6; cursor: default; }
.diy-mini.ghost { border-color: var(--line); background: #fff; color: var(--muted); }
.diy-mini.ghost:hover { background: rgba(0,0,0,0.04); }
.diy-photo { width: 100%; margin-top: 14px; text-align: center; }
.diy-mini.photo { width: 100%; border-color: var(--cyan); }
.diy-file { display: none; }
.diy-photo-tip { font-size: 11px; color: var(--tertiary); margin-top: 6px; line-height: 1.4; }
.diy-photo-err { font-size: 11px; color: #d14343; margin-top: 6px; }

.diy-options { flex: 1; min-width: 0; }
.diy-tabs { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 14px; }
.diy-tab {
  border: 1px solid var(--line); background: #fff; color: var(--muted);
  font-weight: 800; font-size: 12px; font-family: inherit;
  padding: 7px 12px; border-radius: 999px; cursor: pointer; transition: all 0.15s;
}
.diy-tab:hover { background: rgba(0,184,148,0.08); }
.diy-tab.active {
  border-color: var(--teal); color: #fff;
  background: linear-gradient(135deg, var(--teal), var(--cyan));
}
.diy-options-panel {
  background: #fafdfc; border: 1px solid var(--line); border-radius: 14px; padding: 14px;
  min-height: 190px;
}
.diy-option-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
.diy-option {
  border: 1px solid var(--line); background: #fff; border-radius: 12px;
  padding: 10px 6px; cursor: pointer; font-family: inherit;
  display: flex; flex-direction: column; align-items: center; gap: 8px;
  transition: all 0.15s; min-height: 62px;
}
.diy-option:hover { border-color: var(--teal); background: rgba(0,184,148,0.06); }
.diy-option.active {
  border-color: var(--teal); box-shadow: 0 0 0 2px rgba(0,184,148,0.28);
  background: rgba(0,184,148,0.12);
}
.diy-option .swatch {
  display: block; width: 30px; height: 30px; border-radius: 50%;
  border: 2px solid rgba(0,0,0,0.08); box-shadow: inset 0 1px 2px rgba(0,0,0,0.08);
}
.diy-option .opt-label { font-size: 11px; color: var(--muted); font-weight: 700; }
.diy-option .opt-text { font-size: 13px; font-weight: 800; color: var(--ink); }
.diy-option.active .opt-label, .diy-option.active .opt-text { color: var(--deep); }

.diy-actions { display: flex; gap: 10px; margin-top: 20px; }
.diy-btn {
  flex: 1; border: none; cursor: pointer; padding: 12px 0; border-radius: 14px;
  font-size: 14px; font-weight: 800; font-family: inherit; transition: transform 0.15s;
}
.diy-btn.ghost { background: rgba(0,0,0,0.05); color: var(--muted); }
.diy-btn.ghost:hover { background: rgba(0,0,0,0.1); }
.diy-btn.outline { background: #fff; color: var(--teal); border: 1px solid var(--teal); }
.diy-btn.outline:hover { background: rgba(0,184,148,0.08); }
.diy-btn.solid { background: linear-gradient(135deg, var(--teal), var(--cyan)); color: #fff; box-shadow: 0 8px 18px rgba(0,150,136,0.4); }
.diy-btn.solid:hover { transform: translateY(-1px); }
.diy-save-tip { font-size: 11px; color: var(--tertiary); margin-top: 10px; line-height: 1.5; text-align: center; }

.diy-fade-enter-active, .diy-fade-leave-active { transition: opacity 0.25s ease; }
.diy-fade-enter-from, .diy-fade-leave-to { opacity: 0; }
.diy-pop-enter-active, .diy-pop-leave-active { transition: transform 0.28s cubic-bezier(0.2, 0.8, 0.2, 1); }
.diy-pop-enter-from, .diy-pop-leave-to { transform: scale(0.94) translateY(10px); }

@media (max-width: 640px) {
  .diy-body { flex-direction: column; }
  .diy-preview-col { flex: none; }
  .diy-option-grid { grid-template-columns: repeat(4, 1fr); }
  .diy-actions { flex-wrap: wrap; }
}
</style>
