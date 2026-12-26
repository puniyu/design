<script setup lang="ts">
import { useI18n } from '../i18n'
import { nextTick, onBeforeUnmount, ref, useId, useTemplateRef } from 'vue'
import PButton from '../Button/Button.vue'

const { t } = useI18n()
const { request, multiple, accept, maxSize, disabled } = defineProps<{
  request: (file: File, signal: AbortSignal) => Promise<void>
  multiple?: boolean
  accept?: string
  maxSize?: number
  disabled?: boolean
}>()

type Problem =
  | ['upload.format', { name: string; accept: string }]
  | ['upload.size', { name: string; size: number }]

type Entry = {
  file: File
  id: number
  status: 'upload.pending' | 'upload.uploading' | 'upload.cancelled' | 'upload.failure' | 'upload.success'
  controller?: AbortController
}

const picker = useTemplateRef('picker')
const choose = useTemplateRef('choose')
const errorId = useId()
const errors = ref<Problem[]>([])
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
      errors.value.push(['upload.format', { name: file.name, accept: accept ?? '' }])
    } else if (maxSize !== undefined && file.size > maxSize) {
      errors.value.push(['upload.size', { name: file.name, size: maxSize }])
    } else {
      if (!multiple) {
        for (const entry of entries.value) entry.controller?.abort()
        entries.value = []
      }
      entries.value.push({ file, id: nextId++, status: 'upload.pending' })
      if (!multiple) break
    }
  }
  input.value = ''
}

async function upload(entry: Entry, event: MouseEvent) {
  const row = (event.currentTarget as HTMLElement).closest('li')
  if (disabled || entry.controller || entry.status === 'upload.success') return
  const controller = new AbortController()
  entry.controller = controller
  entry.status = 'upload.uploading'
  try {
    await request(entry.file, controller.signal)
    if (!controller.signal.aborted) {
      entry.status = 'upload.success'
      if (row?.contains(document.activeElement)) {
        nextTick(() => row.querySelector('button')?.focus())
      }
    }
  } catch {
    if (!controller.signal.aborted) entry.status = 'upload.failure'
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
  const previous = document.activeElement
  entry.controller.abort()
  delete entry.controller
  entry.status = 'upload.cancelled'
  nextTick(() => {
    if (document.activeElement === previous || document.activeElement === document.body) choose.value?.$el.focus()
  })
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
    >{{ t('upload.choose') }}</PButton>
    <div :id="errorId" role="alert">
      <div v-for="(error, index) in errors" :key="index" class="p-upload__error">{{ t(...error) }}</div>
    </div>
    <ul :aria-label="t('upload.selected')" aria-live="polite" aria-relevant="all">
      <li v-for="(entry, index) in entries" :key="entry.id">
        <span class="p-upload__name">{{ entry.file.name }}</span>
        <span :class="{ 'p-upload__error': entry.status === 'upload.failure' }">{{ t(entry.status) }}</span>
        <PButton
          v-if="entry.status !== 'upload.success'"
          size="sm"
          :disabled
          :loading="!!entry.controller"
          :aria-label="t(entry.status === 'upload.failure' ? 'upload.retryFile' : 'upload.uploadFile', { name: entry.file.name })"
          @click="upload(entry, $event)"
        >{{ entry.status === 'upload.failure' ? t('common.retry') : t('upload.upload') }}</PButton>
        <PButton
          v-if="entry.controller"
          size="sm"
          variant="ghost"
          :disabled
          :aria-label="t('upload.cancelFile', { name: entry.file.name })"
          @click="cancel(entry)"
        >{{ t('common.cancel') }}</PButton>
        <PButton
          v-else
          size="sm"
          variant="ghost"
          :disabled
          :aria-label="t('upload.removeFile', { name: entry.file.name })"
          @click="remove(index)"
        >{{ t('common.remove') }}</PButton>
      </li>
    </ul>
  </div>
</template>
