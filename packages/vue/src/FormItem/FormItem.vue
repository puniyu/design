<script setup lang="ts">
import { useI18n } from '../i18n'
import { computed, inject, nextTick, onUnmounted, ref, useId, watch } from 'vue'
import { formKey, isNativeInvalid } from '../Form/context'

const { t } = useI18n()
const { name, label, required, validator, help, error } = defineProps<{
  name: string
  label: string
  required?: boolean
  validator?: (value: unknown) => string | void | Promise<string | void>
  help?: string
  error?: string
}>()

const form = inject(formKey)!
const id = useId()
const control = () => document.getElementById(id)
const message = ref<string | { key: 'form.required' | 'form.failed' }>('')
const invalid = computed(() => error || (typeof message.value === 'string' ? message.value : message.value.key === 'form.required' ? t(message.value.key, { label }) : t(message.value.key)))
const value = computed(() => form.model[name])
let revision = 0
let pending: Promise<boolean> | undefined

function cancelPending() {
  revision++
  pending = undefined
}

function clearValidate() {
  cancelPending()
  message.value = ''
}

watch(() => label, () => {
  if (pending) {
    form.invalidate()
    cancelPending()
  }
}, { flush: 'sync' })

watch([value, () => name, () => error, () => required], () => {
  form.invalidate()
  clearValidate()
}, { deep: true, flush: 'sync' })

function validate(): Promise<boolean> {
  if (pending) return pending
  const current = revision
  pending = check(current).finally(() => {
    if (current === revision) pending = undefined
  })
  return pending
}

async function check(current: number): Promise<boolean> {
  await nextTick()
  if (current !== revision) return false
  if (control()?.matches(':disabled')) {
    message.value = ''
    return true
  }
  if (error) return false
  const input = value.value
  const empty = input == null || input === false || (typeof input === 'string' && !input.trim())
    || (Array.isArray(input) && !input.length)
  let result: typeof message.value | void
  if (required && empty) {
    result = { key: 'form.required' }
  } else {
    try {
      result = await validator?.(input)
    } catch {
      result = { key: 'form.failed' }
    }
  }
  if (current !== revision) return false
  const element = control()
  if (element?.matches(':disabled')) {
    message.value = ''
    return true
  }
  message.value = result || (isNativeInvalid(element) ? element.validationMessage : '')
  return !message.value
}

onUnmounted(form.register({ validate, clearValidate, control }))

const field = computed(() => ({
  id,
  name,
  required,
  'aria-invalid': invalid.value ? true : undefined,
  'aria-describedby': invalid.value || help ? `${id}-description` : undefined,
  onBlur: validate,
  onChange: validate,
}))
</script>

<template>
  <div class="p-form-item">
    <label :for="id">{{ label }}<span v-if="required" aria-hidden="true"> *</span></label>
    <slot :field />
    <div v-if="invalid || help" :id="`${id}-description`" class="p-form-item-description" :data-error="!!invalid" aria-live="polite">
      {{ invalid || help }}
    </div>
  </div>
</template>
