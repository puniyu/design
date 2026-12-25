<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '多行输入框', group: '表单', order: 30, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref, useTemplateRef } from 'vue'
import { PButton, PTextarea } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { fieldExample, fieldSetup } from '@/components/Demo/codegen'

const presets = {
  项目简介: 'Sakura 是一套轻巧的界面设计系统。\n为桌面和移动端提供一致的交互体验。',
  备注: '周五前完成首页设计。\n记得补充深色主题的截图。',
  意见反馈: '在手机上编辑长文时，工具栏会挡住最后一行。\n希望输入时能自动留出空间。',
  只读: '本次会议纪要已归档。\n如需更正，请联系记录人。',
  错误: '打开页面\n出错了',
}
const maxlength = 200
const error = '内容过短，请补充细节，至少输入 10 个字符。'
const textarea = useTemplateRef('textarea')
const label = ref('项目简介')
const value = ref(presets.项目简介)
const resetCount = ref(0)

const controls = {
  placeholder: '介绍项目的目标与用途',
  rows: { options: [2, 3, 4, 5, 6, 8], default: 4 },
  size: sizes,
  disabled: false,
  readonly: false,
  'aria-invalid': false,
}
const values = ref({ ...controls, size: 'md' as Size, rows: 4 })

function clear() {
  value.value = ''
  textarea.value?.focus()
}

function reset(key: keyof typeof presets = '项目简介') {
  resetCount.value++
  label.value = key === '错误' ? '意见反馈' : key === '只读' ? '会议纪要' : key
  value.value = presets[key]
  values.value = {
    placeholder: key === '项目简介' ? controls.placeholder : `请输入${label.value}`,
    rows: key === '备注' ? 3 : 4,
    size: 'md',
    disabled: false,
    readonly: key === '只读',
    'aria-invalid': key === '错误',
  }
}

const example = computed(() => fieldExample('PTextarea', label.value,
  ` rows="${values.value.rows}" maxlength="${maxlength}"`, {
    ...values.value,
    message: values.value['aria-invalid'] ? error : '',
  }))
</script>

<template>
  <DemoPanel v-model:values="values" :controls="controls"
    :example="example" :setup-code="fieldSetup" @reset="reset()">
    <template #default>
      <div class="field">
        <div class="row">
          <label for="field">{{ label }}</label>
          <span class="caption">{{ value.length }} / {{ maxlength }}</span>
        </div>
        <PTextarea :key="`${values.rows}-${values.size}-${resetCount}`" ref="textarea" id="field" v-model="value"
          :maxlength v-bind="values"
          :aria-invalid="values['aria-invalid'] || undefined" :aria-describedby="values['aria-invalid'] ? 'field-error' : undefined" />
        <p v-if="values['aria-invalid']" id="field-error" role="alert">{{ error }}</p>
      </div>
    </template>
    <template #status>
      <button class="tool" :disabled="values.disabled || values.readonly || !value" @click="clear">清空</button>
    </template>
    <template #presets>
      <PButton v-for="(_, key) in presets" :key="key" variant="secondary" @click="reset(key)">{{ key }}</PButton>
    </template>
  </DemoPanel>
</template>
