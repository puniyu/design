<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '描述列表', group: '展示', order: 117, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PDescriptions } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ contact: ['收件人', '寄件人', '紧急联系人'], showPhone: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('收件人') }, values: {} },
  { get label() { return demo('寄件人明文') }, values: { contact: '寄件人', showPhone: true } },
  { get label() { return demo('紧急联系人') }, values: { contact: '紧急联系人' } },
]

const contacts = {
  收件人: { get name() { return demo('林晓') }, phone: '138 0000 1234' },
  寄件人: { get name() { return demo('陆遥') }, phone: '136 0000 5678' },
  紧急联系人: { get name() { return demo('陈月') }, phone: '159 0000 9012' },
}
const items = computed(() => {
  const { name, phone } = contacts[values.value.contact]
  return [{ label: demo(values.value.contact), value: name }, { label: demo('电话'), value: phone }]
})

const contactIds = { 收件人: 'recipient', 寄件人: 'sender', 紧急联系人: 'emergency' }
const tokens = computed(() => ({
  contactId: JSON.stringify(contactIds[values.value.contact]),
  contactLabel: JSON.stringify(items.value[0].label),
  showPhone: String(values.value.showPhone),
  items: JSON.stringify(items.value),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const showPhone = ref(${tokens.value.showPhone})`)
const example = computed(() => `<PDescriptions :items="items">
  <template #default="{ item }">{{ item.label === '${demo('电话')}' && !showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value }}</template>
</PDescriptions>
<PButton @click="showPhone = !showPhone">{{ showPhone ? '${demo('隐藏号码')}' : '${demo('显示号码')}' }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PDescriptions']">
    <PDescriptions :items="items">
      <template #default="{ item }">{{ item.label === demo('电话') && !values.showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value }}</template>
    </PDescriptions>
    <PButton @click="values.showPhone = !values.showPhone">{{ values.showPhone ? demo('隐藏号码') : demo('显示号码') }}</PButton>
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
    let contact = %%contactId%%;
    let (name, phone) = match contact {
        "sender" => ("陆遥", "136 0000 5678"),
        "emergency" => ("陈月", "159 0000 9012"),
        _ => ("林晓", "138 0000 1234"),
    };
    let show = signal(%%nsh:showPhone%%);
    view().w_full().gap(px(12.0))
        .child(descriptions()
            .item(%%contactLabel%%, text(name))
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
