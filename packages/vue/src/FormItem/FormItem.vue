<script setup lang="ts">
import { computed, inject, nextTick, onUnmounted, ref, useId, watch } from 'vue'
import { formKey, isNativeInvalid } from '../Form/context'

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
const message = ref('')
const invalid = computed(() => error || message.value)
const value = computed(() => form.model[name])
let revision = 0
let pending: Promise<boolean> | undefined

function clearValidate() {
  revision++
  pending = undefined
  message.value = ''
}

watch([value, () => name, () => label, () => error, () => required], () => {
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
  let result
  if (required && empty) {
    result = `请填写${label}`
  } else {
    try {
      result = await validator?.(input)
    } catch {
      result = '校验失败，请重试'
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
