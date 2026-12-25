<script setup lang="ts">
import { nextTick, provide, toRaw, useTemplateRef } from 'vue'
import { formKey, isNativeInvalid, type FormField } from './context'

const { model } = defineProps<{ model: Record<string, unknown> }>()
const emit = defineEmits<{ submit: [event: SubmitEvent] }>()
const initial = structuredClone(toRaw(model))
const element = useTemplateRef<HTMLFormElement>('element')
const fields = new Set<FormField>()
let revision = 0
let submitting = false

function invalidate() {
  revision++
}

provide(formKey, {
  get model() { return model },
  invalidate,
  register(field) {
    fields.add(field)
    invalidate()
    return () => {
      fields.delete(field)
      invalidate()
    }
  },
})

async function validate(): Promise<boolean> {
  const current = ++revision
  await nextTick()
  if (current !== revision) return false
  const items = [...fields]
  const results = await Promise.all(items.map(item => item.validate()))
  await nextTick()
  if (current !== revision) return false
  const registered = new Map(items.map((item, index) => [item.control(), results[index]]))
  for (const control of Array.from(element.value?.elements ?? [])) {
    if (!(control instanceof HTMLElement)) continue
    if (registered.has(control)) {
      if (registered.get(control)) continue
      control.focus()
      return false
    }
    if (isNativeInvalid(control)) {
      control.reportValidity()
      return false
    }
  }
  const first = results.indexOf(false)
  if (first === -1) return true
  items[first]?.control()?.focus()
  return false
}

function clearValidate() {
  invalidate()
  fields.forEach(field => field.clearValidate())
}

function reset() {
  for (const key of Object.keys(model)) {
    if (!Object.hasOwn(initial, key)) delete model[key]
  }
  Object.assign(model, structuredClone(initial))
  clearValidate()
}

async function submit(event: SubmitEvent) {
  if (submitting) return
  submitting = true
  try {
    if (await validate()) emit('submit', event)
  } finally {
    submitting = false
  }
}

defineExpose({ validate, reset, clearValidate })
</script>

<template>
  <form ref="element" class="p-form" novalidate @submit.prevent="submit" @reset.prevent="reset">
    <slot />
  </form>
</template>
