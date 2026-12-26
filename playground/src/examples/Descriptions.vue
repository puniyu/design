<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '描述列表', group: '展示', order: 117, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed } from 'vue'
import { PButton, PDescriptions } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ contact: ['收件人', '寄件人', '紧急联系人'], showPhone: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { label: '收件人', values: {} },
  { label: '寄件人明文', values: { contact: '寄件人', showPhone: true } },
  { label: '紧急联系人', values: { contact: '紧急联系人' } },
]

const contacts = {
  收件人: { name: '林晓', phone: '138 0000 1234' },
  寄件人: { name: '陆遥', phone: '136 0000 5678' },
  紧急联系人: { name: '陈月', phone: '159 0000 9012' },
}
const items = computed(() => {
  const { name, phone } = contacts[values.value.contact]
  return [{ label: values.value.contact, value: name }, { label: '电话', value: phone }]
})

const tokens = computed(() => ({
  showPhone: String(values.value.showPhone),
  items: JSON.stringify(items.value),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const showPhone = ref(${tokens.value.showPhone})`)
const example = `<PDescriptions :items="items">
  <template #default="{ item }">{{ item.label === '电话' && !showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value }}</template>
</PDescriptions>
<PButton @click="showPhone = !showPhone">{{ showPhone ? '隐藏号码' : '显示号码' }}</PButton>`
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PDescriptions']">
    <PDescriptions :items="items">
      <template #default="{ item }">{{ item.label === '电话' && !values.showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value }}</template>
    </PDescriptions>
    <PButton @click="values.showPhone = !values.showPhone">{{ values.showPhone ? '隐藏号码' : '显示号码' }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDescriptions } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [showPhone, setShowPhone] = useState(%%showPhone%%)
  return <>
    <PDescriptions items={items} renderItem={item => item.label === '电话' && !showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value} />
    <PButton onClick={() => setShowPhone(!showPhone)}>{showPhone ? '隐藏号码' : '显示号码'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, descriptions};

{
    let contact = %%nsh:contact%%;
    let (name, phone) = match contact {
        "寄件人" => ("陆遥", "136 0000 5678"),
        "紧急联系人" => ("陈月", "159 0000 9012"),
        _ => ("林晓", "138 0000 1234"),
    };
    let show = signal(%%nsh:showPhone%%);
    view().w_full().gap(px(12.0))
        .child(descriptions()
            .item(contact, text(name))
            .item("电话", text(move || if show.get() { phone.to_owned() } else { phone.replace(" 0000 ", " **** ") })))
        .child(dynamic(move || button(if show.get() { "隐藏号码" } else { "显示号码" })
            .on_press(move || show.set(!show.get()))))
}
</example>

<example framework="flutter">
bool showPhone = %%dart:showPhone%%;
final items = [
  for (final item in %%dart:items%%)
    PDescriptionItem(label: item['label']!, value: item['value']!),
];
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    PDescriptions(
      items: items,
      renderItem: (item, index) {
        final value = item.value.toString();
        return Text(item.label == '电话' && !showPhone
            ? value.replaceFirst(RegExp(r' [0-9]{4} '), ' **** ')
            : value);
      },
    ),
    PButton(
      onPressed: () => setState(() => showPhone = !showPhone),
      child: Text(showPhone ? '隐藏号码' : '显示号码'),
    ),
  ],
)
</example>
