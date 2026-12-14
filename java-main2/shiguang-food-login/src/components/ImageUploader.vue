<script setup>
/**
 * 后台通用图片上传控件（菜品图 / 店铺门头图）。
 *
 * - 点击预览框或「上传」选图，上传成功后 emit 同源地址（/api/uploads/xxx.webp）；
 * - 无自定义图时显示 fallback（前端自动匹配的图库图），保证后台列表不出现碎图；
 * - 「用图片地址」支持直接填 public/images 下的现成图或外链同源图；
 * - 大图会先在浏览器里等比压到 1200px 再上传，避免几 MB 的原图拖慢后台与前台。
 */
import { ref, computed } from 'vue'
import { uploadImage } from '../api/admin.js'

const props = defineProps({
  modelValue: { type: String, default: '' },
  /** dish | shop，仅用于后端文件名前缀 */
  kind: { type: String, default: 'dish' },
  /** 未设置自定义图时的兜底预览（自动匹配图库） */
  fallback: { type: String, default: '' },
  size: { type: Number, default: 92 },
  disabled: { type: Boolean, default: false }
})
const emit = defineEmits(['update:modelValue'])

const fileInput = ref(null)
const uploading = ref(false)
const errMsg = ref('')
const showUrlInput = ref(false)
const urlText = ref('')

const preview = computed(() => props.modelValue || props.fallback)
const boxStyle = computed(() => ({ width: props.size + 'px', height: props.size + 'px' }))

function pick() {
  if (props.disabled || uploading.value) return
  fileInput.value?.click()
}

async function onFile(e) {
  const file = e.target.files && e.target.files[0]
  e.target.value = ''
  if (!file) return
  errMsg.value = ''

  if (!/^image\//.test(file.type)) {
    errMsg.value = '请选择图片文件'
    return
  }
  if (file.size > 20 * 1024 * 1024) {
    errMsg.value = '图片太大（超过 20MB），请先压缩'
    return
  }

  uploading.value = true
  try {
    const prepared = await shrink(file)
    const res = await uploadImage(prepared, props.kind)
    if (!res || !res.url) throw new Error('上传成功但没有返回图片地址')
    emit('update:modelValue', res.url)
  } catch (e2) {
    errMsg.value = e2.message || '上传失败'
  } finally {
    uploading.value = false
  }
}

/** 等比压缩到最长边 1200px；gif 保持原样（避免丢动画），失败则回退原图 */
function shrink(file) {
  if (/gif$/i.test(file.type)) return Promise.resolve(file)
  return new Promise((resolve) => {
    const url = URL.createObjectURL(file)
    const img = new Image()
    img.onload = () => {
      const max = 1200
      const long = Math.max(img.width, img.height)
      if (long <= max && file.size <= 600 * 1024) {
        URL.revokeObjectURL(url)
        resolve(file)
        return
      }
      const scale = long > max ? max / long : 1
      const w = Math.round(img.width * scale)
      const h = Math.round(img.height * scale)
      const canvas = document.createElement('canvas')
      canvas.width = w
      canvas.height = h
      const ctx = canvas.getContext('2d')
      ctx.drawImage(img, 0, 0, w, h)
      URL.revokeObjectURL(url)
      canvas.toBlob((blob) => {
        if (!blob) {
          resolve(file)
          return
        }
        const name = (file.name || 'image').replace(/\.[^.]+$/, '') + '.jpg'
        resolve(new File([blob], name, { type: 'image/jpeg' }))
      }, 'image/jpeg', 0.86)
    }
    img.onerror = () => {
      URL.revokeObjectURL(url)
      resolve(file)
    }
    img.src = url
  })
}

function applyUrl() {
  const v = urlText.value.trim()
  if (!v) {
    errMsg.value = '请填写图片地址'
    return
  }
  emit('update:modelValue', v)
  urlText.value = ''
  showUrlInput.value = false
  errMsg.value = ''
}

function clearImage() {
  emit('update:modelValue', '')
  errMsg.value = ''
}
</script>

<template>
  <div class="img-field">
    <div class="preview" :class="{ uploading }" :style="boxStyle" @click="pick" :title="disabled ? '' : '点击上传图片'">
      <img v-if="preview" :src="preview" alt="预览" />
      <span v-else class="ph">🍽️</span>
      <span v-if="uploading" class="mask"><span class="spin"></span></span>
      <span v-else-if="!disabled" class="hover-tip">更换</span>
    </div>

    <div class="ops">
      <div class="row">
        <button type="button" class="btn primary" :disabled="uploading || disabled" @click="pick">
          {{ uploading ? '上传中…' : '上传图片' }}
        </button>
        <button v-if="modelValue" type="button" class="btn" :disabled="uploading || disabled" @click="clearImage">
          清除
        </button>
      </div>
      <button v-if="!disabled" type="button" class="link" @click="showUrlInput = !showUrlInput">
        {{ showUrlInput ? '收起' : '用图片地址' }}
      </button>
      <div v-if="showUrlInput" class="url-row">
        <input v-model="urlText" type="text" placeholder="/images/xxx.webp 或 https://同源地址" />
        <button type="button" class="btn" @click="applyUrl">确定</button>
      </div>
      <p v-if="errMsg" class="err">{{ errMsg }}</p>
      <p v-else class="hint">{{ modelValue ? '已使用自定义图片' : '当前为自动匹配图库图' }}</p>
    </div>

    <input ref="fileInput" class="file" type="file" accept="image/*" @change="onFile" />
  </div>
</template>

<style scoped>
.img-field { display: flex; gap: 12px; align-items: flex-start; }
.preview {
  position: relative; flex: none; border-radius: 14px; overflow: hidden; cursor: pointer;
  background: #f5f7e9; border: 1.5px solid #e6ead3;
  display: grid; place-items: center; transition: border-color 0.2s, box-shadow 0.2s;
}
.preview:hover { border-color: #a6c85f; box-shadow: 0 0 0 3px rgba(166,200,95,0.15); }
.preview.uploading { cursor: progress; }
.preview img { width: 100%; height: 100%; object-fit: cover; display: block; }
.preview .ph { font-size: 26px; opacity: 0.5; }
.hover-tip {
  position: absolute; inset: auto 0 0 0; text-align: center; font-size: 10px; font-weight: 700;
  color: #fff; background: rgba(61,74,40,0.62); padding: 3px 0; opacity: 0; transition: opacity 0.2s;
}
.preview:hover .hover-tip { opacity: 1; }
.mask { position: absolute; inset: 0; background: rgba(255,255,255,0.72); display: grid; place-items: center; }
.spin {
  width: 18px; height: 18px; border: 2px solid rgba(134,172,62,0.25); border-top-color: #86ac3e;
  border-radius: 50%; animation: sp 0.7s linear infinite;
}
@keyframes sp { to { transform: rotate(360deg); } }

.ops { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 6px; }
.row { display: flex; gap: 8px; flex-wrap: wrap; }
.btn {
  border: 1.5px solid #e6ead3; background: #fff; color: #5d6b3c;
  border-radius: 9px; padding: 6px 12px; font-size: 12px; font-weight: 700; cursor: pointer;
}
.btn:hover:not(:disabled) { background: #f7faee; }
.btn:disabled { opacity: 0.6; cursor: default; }
.btn.primary { border-color: #cfe0a8; background: #f2f7e4; color: #6f9433; }
.link {
  align-self: flex-start; border: none; background: none; color: #7ba239;
  font-size: 12px; font-weight: 700; cursor: pointer; padding: 0;
}
.link:hover { text-decoration: underline; }
.url-row { display: flex; gap: 6px; }
.url-row input {
  flex: 1; min-width: 0; padding: 7px 10px; font-size: 12px;
  border: 1.5px solid #e6ead3; border-radius: 9px; background: #f7f9ec;
}
.url-row input:focus { border-color: #a6c85f; outline: none; }
.hint { font-size: 11px; color: #9aa482; }
.err { font-size: 11px; color: #d9533c; }
.file { display: none; }
</style>
