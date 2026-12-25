<script setup lang="ts">
import { computed, ref, useId, useTemplateRef } from 'vue'
import PButton from '../Button/Button.vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
const id = useId()
const open = ref(false)
const button = useTemplateRef<InstanceType<typeof PButton>>('button')
const trigger = computed<HTMLElement | null>(() => button.value?.$el ?? null)
const panel = useTemplateRef<HTMLElement>('panel')
defineProps<{ content: string }>()
const hovered = ref(false)
const focused = ref(false)
useFloating(trigger, panel, open, 'top')
</script>

<template>
  <PButton v-bind="$attrs" ref="button" :aria-describedby="id"
    @mouseenter="hovered = open = true" @mouseleave="hovered = false; open = open && focused"
    @focus="focused = open = true" @blur="focused = false; open = open && hovered">
    <slot />
  </PButton>
  <div v-if="open" :id ref="panel" v-bind="{ popover: 'manual' }" role="tooltip" class="p-tooltip">
    {{ content }}
  </div>
  <span v-else :id hidden>{{ content }}</span>
</template>

<style lang="scss" src="./style.scss"></style>
