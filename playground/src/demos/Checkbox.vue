<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '复选框', group: '表单', order: 40, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PCheckbox } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { formAttrs } from '@/components/Demo/codegen'

const channels = ['站内消息', '电子邮件', '手机短信']
const presets = ['单个复选框', '部分选中', '全部选中', '禁用'] as const
const single = ref(false)
const checked = ref(false)
const selected = ref(channels.slice(0, 2))
const values = ref({ size: 'md' as Size, disabled: false })
const count = computed(() => selected.value.length)

function reset(preset: typeof presets[number] = '部分选中') {
  single.value = preset === '单个复选框'
  checked.value = false
  selected.value = channels.slice(0, preset === '全部选中' ? channels.length : 2)
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const setupCode = computed(() => "import { ref } from 'vue'\n\n" + (single.value
  ? `const checked = ref<boolean>(${checked.value})`
  : `const channels = ${JSON.stringify(channels)}\nconst selected = ref<string[]>(${JSON.stringify(selected.value)})`))

const example = computed(() => {
  const attrs = formAttrs(values.value)
  if (single.value) return `<PCheckbox v-model="checked"${attrs}>接收更新通知</PCheckbox>`
  return `<fieldset>
  <legend>通知方式</legend>
  <PCheckbox${attrs}
    :model-value="selected.length === channels.length"
    :indeterminate="selected.length > 0 && selected.length < channels.length"
    @update:model-value="selected = $event ? [...channels] : []"
  >全选</PCheckbox>
  <PCheckbox v-for="channel in channels" :key="channel"
    v-model="selected" name="channels" :value="channel"${attrs}
  >{{ channel }}</PCheckbox>
</fieldset>`
})
</script>

<template>
  <DemoPanel v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PCheckbox v-if="single" v-model="checked" v-bind="values">接收更新通知</PCheckbox>
      <fieldset v-else>
        <legend>通知方式</legend>
        <PCheckbox v-bind="values" :model-value="count === channels.length"
          :indeterminate="count > 0 && count < channels.length"
          @update:model-value="selected = $event ? [...channels] : []">全选</PCheckbox>
        <div class="channels">
          <PCheckbox v-for="channel in channels" :key="channel" v-model="selected"
            name="channels" :value="channel" v-bind="values">{{ channel }}</PCheckbox>
        </div>
      </fieldset>
    </template>
    <template #status>
      <output v-if="single">{{ checked ? '已选中' : '未选中' }}</output>
      <output v-else>已选 {{ count }} / {{ channels.length }}</output>
    </template>
    <template #controls>
      <label>选择模式
        <select v-model="single">
          <option :value="false">多选</option>
          <option :value="true">单个复选框</option>
        </select>
      </label>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ preset }}</PButton>
    </template>
  </DemoPanel>
</template>

<style scoped>
fieldset { width: min(100%, 360px); min-width: 0; margin: 0; padding: 0; border: 0; }
legend { padding: 0; margin-bottom: 8px; font-weight: 600; }
.channels { display: flex; flex-wrap: wrap; gap: 4px 20px; margin-top: 8px; padding-top: 8px; border-top: 1px solid var(--line); }
</style>
