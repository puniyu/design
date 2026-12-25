<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '单选按钮', group: '表单', order: 50, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PRadio } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { formAttrs } from '@/components/Demo/codegen'

const options = ['普通配送', '次日达', '门店自提']
const presets = ['普通配送', '门店自提', '禁用'] as const
const delivery = ref('普通配送')
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  delivery.value = preset === '门店自提' ? '门店自提' : '普通配送'
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${JSON.stringify(options)}
const delivery = ref<string>(${JSON.stringify(delivery.value)})`)

const example = computed(() => {
  const attrs = formAttrs(values.value)
  return `<fieldset>
  <legend>配送方式</legend>
  <PRadio v-for="option in options" :key="option" v-model="delivery" name="delivery" :value="option"${attrs}>{{ option }}</PRadio>
</fieldset>`
})
</script>

<template>
  <DemoPanel v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <fieldset>
        <legend>配送方式</legend>
        <PRadio v-for="option in options" :key="option" v-model="delivery" name="delivery" :value="option" v-bind="values">{{ option }}</PRadio>
      </fieldset>
    </template>
    <template #status>
      <output>{{ delivery }}</output>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ preset }}</PButton>
    </template>
  </DemoPanel>
</template>

<style scoped>
fieldset { min-width: 0; margin: 0; padding: 0; border: 0; }
legend { padding: 0; margin-bottom: 8px; font-weight: 600; }
.p-radio { margin-inline-end: 16px; }
</style>
