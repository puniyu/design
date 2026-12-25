import { defineDemo } from '@/components/Demo/defineDemo'

export default defineDemo({
  title: '加载中',
  group: '反馈',
  order: 130,
  controls: { label: ['正在加载文章', '正在保存草稿', '正在上传图片'] },
})
