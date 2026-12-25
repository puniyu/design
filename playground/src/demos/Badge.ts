import { defineDemo, variants } from '@/components/Demo/defineDemo'

const labels = ['3', '12', '99+', '完成', '待办', '8']

export default defineDemo({
  title: '徽标',
  group: '展示',
  order: 90,
  controls: { variant: { options: variants, default: 'accent' } },
  text: '12',
  previewPresets: true,
  presets: variants.map((variant, index) => ({
    label: labels[index],
    values: { text: labels[index], variant },
  })),
})
