<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '输入框', group: '表单', order: 20, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref, useTemplateRef } from 'vue'
import { PButton, PInput } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { fieldExample, fieldSetup } from '@/components/Demo/codegen'

const fields = {
  text: ['昵称', '小樱', '昵称已被使用，请换一个昵称。'],
  search: ['搜索组件', '输入组件名称', '关键词过短，请输入至少两个字。'],
  password: ['密码', '请输入演示密码', '密码过短，请输入至少八个字符。'],
  email: ['电子邮箱', 'name@example.com', '邮箱格式有误，请输入完整地址，如 name@example.com。'],
  url: ['网站地址', 'https://example.com', '地址缺少协议，请以 https:// 开头。'],
  tel: ['手机号码', '请输入手机号码', '号码格式有误，请输入 11 位数字。'],
} as const
type FieldType = keyof typeof fields
const presets = ['text', 'search', 'password', 'email'] as const
const type = ref<FieldType>('text')
const input = useTemplateRef('input')
const value = ref('')
const count = computed(() => Array.from(value.value).length)
const field = computed(() => fields[type.value])

const controls = {
  placeholder: fields.text[1] as string,
  size: sizes,
  disabled: false,
  readonly: false,
  'aria-invalid': false,
}
const values = ref({ ...controls, size: 'md' as Size })

function clear() {
  value.value = ''
  input.value?.focus()
}

function changeType() {
  value.value = ''
  values.value.placeholder = field.value[1]
}

function reset(next: FieldType = 'text', error = false) {
  type.value = next
  values.value = { ...controls, size: 'md', 'aria-invalid': error }
  changeType()
  if (error) value.value = 'sakura@'
}

const example = computed(() => fieldExample('PInput', field.value[0],
  type.value === 'text' ? '' : ` type="${type.value}"`, {
    ...values.value,
    message: values.value['aria-invalid'] ? field.value[2] : '',
  }))
</script>

<template>
  <DemoPanel v-model:values="values" :controls="controls"
    :example="example" :setup-code="fieldSetup" @reset="reset()">
    <template #default>
      <div class="field">
        <div class="row">
          <label for="field">{{ field[0] }}</label>
          <span v-if="type !== 'password'" class="caption">{{ count }} 字符</span>
        </div>
        <PInput ref="input" id="field" v-model="value" :type v-bind="values"
          :aria-invalid="values['aria-invalid'] || undefined" :aria-describedby="values['aria-invalid'] ? 'field-error' : undefined" />
        <p v-if="values['aria-invalid']" id="field-error" role="alert">{{ field[2] }}</p>
      </div>
    </template>
    <template #status>
      <button class="tool" :disabled="values.disabled || values.readonly || !value" @click="clear">清空</button>
    </template>
    <template #controls>
      <label>type
        <select v-model="type" @change="changeType">
          <option v-for="(_, key) in fields" :key="key">{{ key }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <PButton v-for="key in presets" :key="key" variant="secondary" @click="reset(key)">{{ fields[key][0] }}</PButton>
      <PButton variant="secondary" @click="reset('email', true)">邮箱格式错误</PButton>
    </template>
  </DemoPanel>
</template>
