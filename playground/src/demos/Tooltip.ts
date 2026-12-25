import { defineDemo } from '@/components/Demo/defineDemo'

export default defineDemo({
  title: '文字提示',
  group: '浮层',
  order: 160,
  staticProps: { content: '仅自己可见，发布后所有人可读' },
  content: '保存草稿',
})
