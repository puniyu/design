<script setup lang="ts">
import { useI18n } from '../i18n'
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
const { options, disabled, size = 'md' } = defineProps<{
  options: readonly string[]
  disabled?: boolean
  size?: 'sm' | 'md' | 'lg'
}>()
const { t } = useI18n()
const model = defineModel<string>({ default: '' })
const trigger = useTemplateRef<HTMLInputElement>('trigger')
const panel = useTemplateRef<HTMLElement>('panel')
const id = useId()
const active = ref(-1)
const open = ref(false)
const filtered = computed(() => {
  const text = model.value.toLowerCase()
  return text ? options.filter(item => item.toLowerCase().includes(text)) : options.slice()
})
useFloating(trigger, panel, open)
watch(() => disabled, () => { open.value = false })
watch([filtered, open], () => { active.value = -1 }, { flush: 'sync' })
watch(active, index => panel.value?.children[index]?.scrollIntoView({ block: 'nearest' }), { flush: 'post' })

async function onInput(event: Event) {
  open.value = true
  if ((event as InputEvent).isComposing) return
  await nextTick()
  if (trigger.value && trigger.value.value !== model.value) trigger.value.value = model.value
}

function choose(item: string) {
  model.value = item
  open.value = false
}

function keydown(event: KeyboardEvent) {
  const count = filtered.value.length
  if (disabled || event.isComposing || !count) return
  const item = filtered.value[active.value]
  if (event.key === 'Enter' && open.value && item !== undefined) {
    event.preventDefault()
    choose(item)
  }
  if (event.key !== 'ArrowDown' && event.key !== 'ArrowUp') return
  event.preventDefault()
  open.value = true
  active.value = event.key === 'ArrowDown' ? (active.value + 1) % count : active.value <= 0 ? count - 1 : active.value - 1
}

defineExpose({ focus: () => trigger.value?.focus() })
</script>

<template>
  <span class="p-autocomplete">
    <input ref="trigger" :placeholder="t('common.search')" v-bind="$attrs" v-model="model" class="p-select" :data-size="size" :disabled="disabled"
      role="combobox" autocomplete="off" aria-autocomplete="list" :aria-expanded="open && !!filtered.length"
      :aria-controls="open && filtered.length ? id : undefined" :aria-activedescendant="open && active >= 0 ? id + '-' + active : undefined"
      @click="open = true" @input="onInput" @blur="open = false" @keydown="keydown" />
    <span v-if="open && filtered.length" :id="id" ref="panel" class="p-select-panel" role="listbox" v-bind="{ popover: 'manual' }" @mousedown.prevent @click.prevent>
      <span v-for="(item, index) in filtered" :id="id + '-' + index" :key="index" role="option"
        v-memo="[item, item === model, index === active]"
        :aria-selected="item === model" :data-active="index === active" @click="choose(item)">{{ item }}</span>
    </span>
  </span>
</template>
