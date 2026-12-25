<script setup lang="ts">
import { nextTick, onBeforeUnmount, ref, useId, useTemplateRef } from 'vue'
import PButton from '../Button/Button.vue'

const { request, multiple, accept, maxSize, disabled } = defineProps<{
  request: (file: File, signal: AbortSignal) => Promise<void>
  multiple?: boolean
  accept?: string
  maxSize?: number
  disabled?: boolean
}>()

type Entry = {
  file: File
  id: number
  status: '待上传' | '上传中' | '已取消' | '上传失败' | '上传成功'
  controller?: AbortController
}

const picker = useTemplateRef('picker')
const choose = useTemplateRef('choose')
const errorId = useId()
const errors = ref<string[]>([])
const entries = ref<Entry[]>([])
let nextId = 0

function selectFiles() {
  const input = picker.value
  if (!input?.files?.length || disabled) return
  const rules = accept?.toLowerCase().split(',').map(rule => rule.trim()).filter(Boolean)
  errors.value = []
  for (const file of input.files) {
    const type = file.type.toLowerCase()
    if (rules?.length && !rules.some(rule => {
      if (rule.startsWith('.')) return file.name.toLowerCase().endsWith(rule)
      if (rule.endsWith('/*')) return type.startsWith(rule.slice(0, -1))
      return type === rule
    })) {
      errors.value.push(file.name + ' 格式不支持，请选择 ' + accept)
    } else if (maxSize !== undefined && file.size > maxSize) {
      errors.value.push(file.name + ' 过大，请选择不超过 ' + maxSize + ' 字节的文件')
    } else {
      if (!multiple) {
        for (const entry of entries.value) entry.controller?.abort()
        entries.value = []
      }
      entries.value.push({ file, id: nextId++, status: '待上传' })
      if (!multiple) break
    }
  }
  input.value = ''
}

async function upload(entry: Entry, event: MouseEvent) {
  const row = (event.currentTarget as HTMLElement).closest('li')
  if (disabled || entry.controller || entry.status === '上传成功') return
  const controller = new AbortController()
  entry.controller = controller
  entry.status = '上传中'
  try {
    await request(entry.file, controller.signal)
    if (!controller.signal.aborted) {
      entry.status = '上传成功'
      if (row?.contains(document.activeElement)) {
        nextTick(() => row.querySelector('button')?.focus())
      }
    }
  } catch {
    if (!controller.signal.aborted) entry.status = '上传失败'
  } finally {
    if (!controller.signal.aborted) delete entry.controller
  }
}

function remove(index: number) {
  if (disabled || entries.value[index]?.controller) return
  entries.value.splice(index, 1)
  choose.value?.$el.focus()
}

function cancel(entry: Entry) {
  if (disabled || !entry.controller) return
  entry.controller.abort()
  delete entry.controller
  entry.status = '已取消'
  nextTick(() => choose.value?.$el.focus())
}

onBeforeUnmount(() => {
  for (const entry of entries.value) entry.controller?.abort()
})
</script>

<template>
  <div class="p-upload">
    <input ref="picker" hidden type="file" :multiple :accept :disabled @change="selectFiles" />
    <PButton
      ref="choose"
      variant="secondary"
      :disabled="disabled || (!multiple && entries.some(entry => entry.controller))"
      :aria-invalid="!!errors.length"
      :aria-describedby="errors.length ? errorId : undefined"
      @click="picker?.click()"
    >选择文件</PButton>
    <div :id="errorId" role="alert">
      <div v-for="(error, index) in errors" :key="index" class="p-upload__error">{{ error }}</div>
    </div>
    <ul aria-label="已选文件" aria-live="polite" aria-relevant="all">
      <li v-for="(entry, index) in entries" :key="entry.id">
        <span class="p-upload__name">{{ entry.file.name }}</span>
        <span :class="{ 'p-upload__error': entry.status === '上传失败' }">{{ entry.status }}</span>
        <PButton
          v-if="entry.status !== '上传成功'"
          size="sm"
          :disabled
          :loading="!!entry.controller"
          :aria-label="(entry.status === '上传失败' ? '重试 ' : '上传 ') + entry.file.name"
          @click="upload(entry, $event)"
        >{{ entry.status === '上传失败' ? '重试' : '上传' }}</PButton>
        <PButton
          v-if="entry.controller"
          size="sm"
          variant="ghost"
          :disabled
          :aria-label="'取消上传 ' + entry.file.name"
          @click="cancel(entry)"
        >取消</PButton>
        <PButton
          v-else
          size="sm"
          variant="ghost"
          :disabled
          :aria-label="'移除 ' + entry.file.name"
          @click="remove(index)"
        >移除</PButton>
      </li>
    </ul>
  </div>
</template>
