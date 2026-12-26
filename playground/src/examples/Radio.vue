<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'radio.title', group: 'group.form', order: 50, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PRadio } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const options = ['radio.standardDelivery', 'radio.nextDayDelivery', 'radio.storePickup']
const presets = ['radio.standardDelivery', 'radio.storePickup', 'radio.disabled'] as const
const delivery = ref('radio.standardDelivery')
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  delivery.value = preset === 'radio.storePickup' ? 'radio.storePickup' : 'radio.standardDelivery'
  values.value = { size: 'md', disabled: preset === 'radio.disabled' }
}

const tokens = computed<Record<string, string>>(() => ({
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  options: JSON.stringify(options.map(demo)),
  delivery: JSON.stringify(demo(delivery.value)),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${JSON.stringify(options.map(demo))}
const delivery = ref<string>(${JSON.stringify(demo(delivery.value))})`)

const example = computed(() => {
  const attrs = formAttrs(values.value)
  return `<fieldset>
  <legend>${escapeMarkup(demo('radio.deliveryMethod'))}</legend>
  <PRadio v-for="option in options" :key="option" v-model="delivery" name="delivery" :value="option"${attrs}>{{ option }}</PRadio>
</fieldset>`
})
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <fieldset class="delivery-demo">
        <legend>{{ demo('radio.deliveryMethod') }}</legend>
        <PRadio v-for="option in options" :key="option" v-model="delivery" name="delivery" :value="option" v-bind="values">{{ demo(option) }}</PRadio>
      </fieldset>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<style>
.delivery-demo { min-width: 0; margin: 0; padding: 0; border: 0; }
.delivery-demo legend { padding: 0; margin-bottom: 8px; font-weight: 600; }
.delivery-demo .p-radio { margin-inline-end: 16px; }
</style>

<example framework="flutter">
String delivery = %%dart:delivery%%;
final options = <String>%%dart:options%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
  const Text('%%dart:radio.deliveryMethod%%'),
  RadioGroup<String>(
    groupValue: delivery,
    onChanged: (next) { if (next != null) setState(() => delivery = next); },
    child: Wrap(spacing: 16, runSpacing: 4, children: [
      for (final option in options)
        PRadio(value: option, label: option, size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,),
    ]),
  ),
])
</example>

<example framework="react">
import { useState } from 'react'
import { PRadio } from '@puniyu/design/react'

export default function Example() {
  const options = %%options%%
  const [delivery, setDelivery] = useState(%%delivery%%)
  return (
    <fieldset>
      <legend>%%markup:radio.deliveryMethod%%</legend>
      {options.map(option => <PRadio key={option} name="delivery" value={option}%%attrs%%
        checked={delivery === option} onChange={() => setDelivery(option)}>{option}</PRadio>)}
    </fieldset>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{radio, Size};

{
    let delivery = signal(%%delivery%%);
    let options = %%options%%;
    let disabled = %%nsh:disabled%%;
    let mut group = view()
        .role(AccessibilityRole::Radiogroup)
        .label("%%rust:radio.deliveryMethod%%")
        .flex_row()
        .flex_wrap()
        .gap(px(16.0))
        .on_key_down(move |event: &nsh_core::KeyEvent| {
            if disabled || event.is_composing {
                return;
            }
            let count = options.len();
            let step = match event.key.as_ref() {
                "ArrowUp" | "ArrowLeft" => count - 1,
                "ArrowDown" | "ArrowRight" => 1,
                _ => return,
            };
            if let Some(index) = options.iter().position(|&option| option == delivery.get()) {
                delivery.set(options[(index + step) % count]);
            }
        });
    for option in options {
        group = group.child(
            radio(option)
                .size(Size::%%nshSize%%)
                .disabled(disabled)
                .checked(move || delivery.get() == option)
                .on_value_change(move |_| delivery.set(option)),
        );
    }
    group
}
</example>
