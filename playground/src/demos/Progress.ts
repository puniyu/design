import { defineDemo } from '@/components/Demo/defineDemo'

export default defineDemo({
  title: '进度条',
  group: '反馈',
  order: 140,
  controls: { value: { default: 45, min: 0, max: 100 }, label: '上传进度' },
})
