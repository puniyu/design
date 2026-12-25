import { defineDemo, variants } from '@/components/Demo/defineDemo'

const labels = ['设计', '精选', '审核中', '已发布', '待确认', '失败']

export default defineDemo({
  title: '标签',
  group: '展示',
  order: 80,
  controls: { variant: variants },
  text: '设计',
  previewPresets: true,
  presets: variants.map((variant, index) => ({
    label: labels[index],
    values: { text: labels[index], variant },
  })),
})
