<script setup lang="ts">
import { computed, onBeforeUnmount, ref, useId, useTemplateRef } from 'vue'
import PButton from '../Button/Button.vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
const id = useId()
const open = ref(false)
const button = useTemplateRef<InstanceType<typeof PButton>>('button')
const trigger = computed<HTMLElement | null>(() => button.value?.$el ?? null)
const panel = useTemplateRef<HTMLElement>('panel')
defineProps<{ content: string }>()
const focused = ref(false)
let timer: number | undefined

function enter() {
  window.clearTimeout(timer)
  open.value = true
}

function leave() {
  window.clearTimeout(timer)
  timer = window.setTimeout(() => {
    if (!focused.value) open.value = false
  }, 150)
}

function blur() {
  focused.value = false
  if (!trigger.value?.matches(':hover') && !panel.value?.matches(':hover')) open.value = false
}

onBeforeUnmount(() => window.clearTimeout(timer))
useFloating(trigger, panel, open, 'top')
</script>

<template>
  <PButton v-bind="$attrs" ref="button" :aria-describedby="id"
    @mouseenter="enter" @mouseleave="leave"
    @focus="focused = open = true" @blur="blur">
    <slot />
  </PButton>
  <div v-if="open" :id ref="panel" v-bind="{ popover: 'manual' }" role="tooltip" class="p-tooltip"
    @mouseenter="enter" @mouseleave="leave">
    {{ content }}
  </div>
  <span v-else :id hidden>{{ content }}</span>
</template>
