<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '选择器', group: '表单', order: 70, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PSelect } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { formAttrs } from '@/components/Demo/codegen'

const options = [5, 15, 30, 60]
const presets = ['5 分钟', '30 分钟', '禁用', '可搜索', '多选'] as const
const choices = [0, ...options].map(value => ({
  value, label: value ? `提前 ${value} 分钟` : '准时', disabled: value === 15,
}))
const mode = ref<typeof presets[number]>(presets[0])
const multiple = computed(() => mode.value === '多选')
const custom = computed(() => multiple.value || mode.value === '可搜索')
const reminders = ref([0, 30])
const minutes = ref(5)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  mode.value = preset
  reminders.value = [0, 30]
  minutes.value = preset === '30 分钟' ? 30 : 5
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${JSON.stringify(custom.value ? choices : options)}
const minutes = ref<number${multiple.value ? '[]' : ''}>(${JSON.stringify(multiple.value ? reminders.value : minutes.value)})`)

const example = computed(() => {
  const attrs = formAttrs(values.value)
  if (custom.value) return `<label for="reminder">提醒时间</label>
<PSelect id="reminder" v-model="minutes" :options="options" searchable${multiple.value ? ' multiple' : ''} placeholder="选择提醒时间"${attrs} />`
  return `<label>提醒时间
  <PSelect v-model="minutes"${attrs}>
    <option v-for="option in options" :key="option" :value="option">提前 {{ option }} 分钟</option>
  </PSelect>
</label>`
})
</script>

<template>
  <DemoPanel v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <div v-if="custom">
        <label for="reminder">提醒时间</label>
        <PSelect v-if="multiple" id="reminder" v-model="reminders" :options="choices" searchable multiple
          placeholder="选择提醒时间" v-bind="values" />
        <PSelect v-else id="reminder" v-model="minutes" :options="choices" searchable placeholder="选择提醒时间" v-bind="values" />
      </div>
      <label v-else>提醒时间
        <PSelect v-model="minutes" v-bind="values">
          <option v-for="option in options" :key="option" :value="option">提前 {{ option }} 分钟</option>
        </PSelect>
      </label>
    </template>
    <template #status>
      <output>{{ multiple ? JSON.stringify(reminders) : minutes }} 分钟</output>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ preset }}</PButton>
    </template>
  </DemoPanel>
</template>

<style scoped>
div, label { display: grid; gap: 8px; width: min(100%, 320px); }
</style>
