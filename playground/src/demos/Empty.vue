<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '空状态', group: '展示', order: 110, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PEmpty, PButton } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { escapeMarkup } from '@/components/Demo/codegen'

const presets = [
  { message: '没有符合筛选条件的项目', action: '清除筛选', result: '全部项目 · 设计系统' },
  { message: '还没有项目', action: '创建项目', result: '未命名项目' },
  { message: '暂无新通知', action: '', result: '' },
] as const
const state = ref<typeof presets[number]>(presets[0])
const text = ref<string>(state.value.message)
const message = computed(() => text.value.trim() || state.value.message)
const done = ref(false)
const setupCode = "import { ref } from 'vue'\n\nconst done = ref(false)"
const example = computed(() => {
  const attr = `message="${escapeMarkup(message.value)}"`
  const { action, result } = state.value
  if (!action) return `<PEmpty ${attr} />`
  return `<div v-if="done" role="status">${result}</div>
<PEmpty v-else ${attr}>
  <template #action>
    <PButton @click="done = true">${action}</PButton>
  </template>
</PEmpty>`
})

function reset(item: typeof presets[number] = presets[0]) {
  state.value = item
  text.value = item.message
  done.value = false
}
</script>

<template>
  <DemoPanel :example="example" :imports="state.action ? ['PEmpty', 'PButton'] : ['PEmpty']" :setup-code="state.action ? setupCode : undefined" @reset="reset()">
    <template #default>
      <div v-if="done" role="status">{{ state.result }}</div>
      <PEmpty v-else :message="message">
        <template v-if="state.action" #action>
          <PButton @click="done = true">{{ state.action }}</PButton>
        </template>
      </PEmpty>
    </template>
    <template #controls>
      <label>message<input v-model="text" type="text" :placeholder="state.message" @input="done = false"></label>
      <label>action
        <select :value="state.action" @change="reset(presets[($event.target as HTMLSelectElement).selectedIndex])">
          <option v-for="item in presets" :key="item.message" :value="item.action">{{ item.action || '无' }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <button v-for="item in presets" :key="item.message" class="tool" type="button" @click="reset(item)">
        {{ item.message }}
      </button>
    </template>
  </DemoPanel>
</template>
