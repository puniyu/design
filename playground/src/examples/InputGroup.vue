<script lang="ts">
import { definePlayground, sizes, type PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'inputGroup.title', group: 'group.form', order: 21, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { nshString } from '@/components/Playground/nsh'
import { dartString } from '@/components/Playground/flutter'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PInput, PInputGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({ size: sizes, prepend: true, append: true })
const name = ref('sakura')
const presets = ['inputGroup.complete', 'inputGroup.prefixOnly', 'inputGroup.buttonOnly'] as const
function reset(preset: typeof presets[number] = 'inputGroup.complete') {
  name.value = 'sakura'
  values.value = { size: 'md', prepend: preset !== 'inputGroup.buttonOnly', append: preset !== 'inputGroup.prefixOnly' }
}
const tokens = computed(() => {
  const { size, prepend, append } = values.value
  return {
    fieldSize: size,
    before: prepend ? ' prepend="@"' : '',
    after: append ? ` append={<PButton size="${size}" onClick={() => setName('')}>${escapeMarkup(demo('inputGroup.clear'))}</PButton>}` : '',
    rustBefore: prepend ? '.prepend(text("@"))' : '',
    rustAfter: append ? `.append(puniyu_design::button(${nshString(demo('inputGroup.clear'))}).size(size).on_press(move || name.set(String::new())))` : '',
    dartBefore: prepend ? "prepend: const Text('@')," : '',
    dartAfter: append ? `append: PButton(size: PSize.${size}, onPressed: () => setState(() => name = ''), child: const Text(${dartString(demo('inputGroup.clear'))})),` : '',
  }
})
const setupCode = `import { ref } from 'vue'

const name = ref('sakura')`
const example = computed(() => `<label for="username">${escapeMarkup(demo('inputGroup.username'))}</label>
<PInputGroup aria-label="${escapeMarkup(demo('inputGroup.username'))}">${values.value.prepend ? '\n  <template #prepend>@</template>' : ''}
  <PInput id="username" v-model="name" size="${values.value.size}" />${values.value.append ? `
  <template #append><PButton size="${values.value.size}" @click="name = ''">${escapeMarkup(demo('inputGroup.clear'))}</PButton></template>` : ''}
</PInputGroup>`)
</script>

<template>
  <Playground v-model:values="values" :controls :tokens :example :setup-code="setupCode"
    :imports="['PInputGroup', 'PInput', 'PButton']" @reset="reset()">
    <template #default>
      <div>
        <label for="username">{{ demo('inputGroup.username') }}</label>
        <PInputGroup :aria-label="demo('inputGroup.username')">
          <template v-if="values.prepend" #prepend>@</template>
          <PInput id="username" v-model="name" :size="values.size" />
          <template v-if="values.append" #append><PButton :size="values.size" @click="name = ''">{{ demo('inputGroup.clear') }}</PButton></template>
        </PInputGroup>
      </div>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PInputGroup, PInput, PButton } from '@puniyu/design/react'

export default function Example() {
  const [name, setName] = useState('sakura')
  return <div>
    <label htmlFor="username">%%markup:inputGroup.username%%</label>
    <PInputGroup aria-label="%%markup:inputGroup.username%%"%%before%%%%after%%>
      <PInput id="username" size="%%fieldSize%%" value={name} onChange={e => setName(e.target.value)} />
    </PInputGroup>
  </div>
}
</example>

<example framework="nsh">
use puniyu_design::{Size, input_group, styles::color};

{
    let name = signal(String::from("sakura"));
    let size = Size::%%nshSize%%;
    view().flex_col().gap(px(8.)).child(text("%%rust:inputGroup.username%%"))
        .child(input_group("%%rust:inputGroup.username%%", name).size(size)%%rustBefore%%%%rustAfter%%)
}
</example>

<example framework="flutter">
String name = 'sakura';
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 8,
  children: [
    const Text('%%dart:inputGroup.username%%'),
    PInputGroup(
      label: '%%dart:inputGroup.username%%', value: name, size: PSize.%%enum:size%%,
      onChanged: (value) => setState(() => name = value),
      %%dartBefore%%
      %%dartAfter%%
    ),
  ],
)
</example>
