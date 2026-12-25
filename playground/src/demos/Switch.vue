<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '开关', group: '表单', order: 60, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PSwitch } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { formAttrs } from '@/components/Demo/codegen'

const presets = ['关闭', '开启', '禁用'] as const
const enabled = ref(false)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  enabled.value = preset !== '关闭'
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const setupCode = computed(() => `import { ref } from 'vue'

const enabled = ref<boolean>(${JSON.stringify(enabled.value)})`)

const example = computed(() => {
  const attrs = formAttrs(values.value)
  return `<PSwitch v-model="enabled"${attrs}>自动保存</PSwitch>`
})
</script>

<template>
  <DemoPanel v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PSwitch v-model="enabled" v-bind="values">自动保存</PSwitch>
    </template>
    <template #status>
      <output>{{ enabled ? '已开启' : '已关闭' }}</output>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ preset }}</PButton>
    </template>
  </DemoPanel>
</template>
