<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '表单项', group: '表单', order: 72 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { reactive, ref, useTemplateRef } from 'vue'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/vue'

const form = useTemplateRef('form')
const available = ref('')
const model = reactive({ username: '' })

async function checkUsername(value: unknown) {
  if (!/^[a-z]{3,16}$/.test(String(value))) return '请输入 3 到 16 个小写英文字母'
  await new Promise(resolve => setTimeout(resolve, 400))
  if (value === 'sakura') return '这个用户名已被使用，请换一个'
}
</script>

<template>
  <PForm style="width: min(100%, 320px); min-width: 0" ref="form" :model @submit="available = model.username" @input="available = ''">
    <PFormItem v-slot="{ field }" name="username" label="用户名" required :validator="checkUsername"
      help="输入 sakura 可查看用户名被占用时的提示。">
      <PInput v-model="model.username" v-bind="field" autocomplete="username" />
    </PFormItem>
    <div style="display: flex; flex-wrap: wrap; gap: 8px">
      <PButton type="submit">检查用户名</PButton>
      <PButton variant="secondary" @click="form?.clearValidate()">清除提示</PButton>
    </div>
    <output v-if="available">用户名 {{ available }} 可以使用</output>
  </PForm>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/react'

async function checkUsername(value: string) {
  if (!/^[a-z]{3,16}$/.test(value)) return '请输入 3 到 16 个小写英文字母'
  await new Promise(resolve => setTimeout(resolve, 400))
  if (value === 'sakura') return '这个用户名已被使用，请换一个'
}

export default function Example() {
  const [username, setUsername] = useState('')
  const [available, setAvailable] = useState('')
  return <PForm style={{ width: 'min(100%, 320px)', minWidth: 0 }}
    onSubmit={() => setAvailable(username)} onInput={() => setAvailable('')}>
    <PFormItem name="username" label="用户名" required validator={checkUsername}
      help="输入 sakura 可查看用户名被占用时的提示。">
      {field => <PInput {...field} autoComplete="username" value={username}
        onChange={event => setUsername(event.currentTarget.value)} />}
    </PFormItem>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
      <PButton type="submit">检查用户名</PButton>
      <PButton type="reset" variant="secondary">清除提示</PButton>
    </div>
    {available && <output>用户名 {available} 可以使用</output>}
  </PForm>
}
</example>
