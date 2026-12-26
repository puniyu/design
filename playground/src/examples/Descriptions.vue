<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'descriptions.title', group: 'group.display', order: 117, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { vueLiteral } from '@/i18n/example'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PDescriptions } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ contact: ['descriptions.recipient', 'descriptions.sender', 'descriptions.emergencyContact'], showPhone: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('descriptions.recipient') }, values: {} },
  { get label() { return demo('descriptions.showSenderDetails') }, values: { contact: 'descriptions.sender', showPhone: true } },
  { get label() { return demo('descriptions.emergencyContact') }, values: { contact: 'descriptions.emergencyContact' } },
]

const contacts = {
  'descriptions.recipient': { get name() { return demo('descriptions.linXiao') }, phone: '138 0000 1234' },
  'descriptions.sender': { get name() { return demo('descriptions.luYao') }, phone: '136 0000 5678' },
  'descriptions.emergencyContact': { get name() { return demo('descriptions.chenYue') }, phone: '159 0000 9012' },
}
const items = computed(() => {
  const { name, phone } = contacts[values.value.contact]
  return [{ label: demo(values.value.contact), value: name }, { label: demo('descriptions.phone'), value: phone }]
})

const contactIds = { 'descriptions.recipient': 'recipient', 'descriptions.sender': 'sender', 'descriptions.emergencyContact': 'emergency' }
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
  <template #default="{ item }">{{ item.label === ${vueLiteral(demo('descriptions.phone'))} && !showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value }}</template>
</PDescriptions>
<PButton @click="showPhone = !showPhone">{{ showPhone ? ${vueLiteral(demo('descriptions.hideNumber'))} : ${vueLiteral(demo('descriptions.showNumber'))} }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PDescriptions']">
    <PDescriptions :items="items">
      <template #default="{ item }">{{ item.label === demo('descriptions.phone') && !values.showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value }}</template>
    </PDescriptions>
    <PButton @click="values.showPhone = !values.showPhone">{{ values.showPhone ? demo('descriptions.hideNumber') : demo('descriptions.showNumber') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDescriptions } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [showPhone, setShowPhone] = useState(%%showPhone%%)
  return <>
    <PDescriptions items={items} renderItem={item => item.label === '%%js:descriptions.phone%%' && !showPhone ? item.value.replace(/ [0-9]{4} /, ' **** ') : item.value} />
    <PButton onClick={() => setShowPhone(!showPhone)}>{showPhone ? '%%js:descriptions.hideNumber%%' : '%%js:descriptions.showNumber%%'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, descriptions};

{
    let contact = %%contactId%%;
    let (name, phone) = match contact {
        "sender" => ("%%rust:descriptions.luYao%%", "136 0000 5678"),
        "emergency" => ("%%rust:descriptions.chenYue%%", "159 0000 9012"),
        _ => ("%%rust:descriptions.linXiao%%", "138 0000 1234"),
    };
    let show = signal(%%nsh:showPhone%%);
    view().w_full().gap(px(12.0))
        .child(descriptions()
            .item(%%contactLabel%%, text(name))
            .item("%%rust:descriptions.phone%%", text(move || if show.get() { phone.to_owned() } else { phone.replace(" 0000 ", " **** ") })))
        .child(dynamic(move || button(if show.get() { "%%rust:descriptions.hideNumber%%" } else { "%%rust:descriptions.showNumber%%" })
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
        return Text(item.label == '%%dart:descriptions.phone%%' && !showPhone
            ? value.replaceFirst(RegExp(r' [0-9]{4} '), ' **** ')
            : value);
      },
    ),
    PButton(
      onPressed: () => setState(() => showPhone = !showPhone),
      child: Text(showPhone ? '%%dart:descriptions.hideNumber%%' : '%%dart:descriptions.showNumber%%'),
    ),
  ],
)
</example>
