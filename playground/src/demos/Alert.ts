import { defineDemo } from '@/components/Demo/defineDemo'

const messages = {
  info: '提示：草稿每分钟自动保存一次。',
  success: '草稿已保存。',
  warning: '存储空间即将用完，请清理旧草稿。',
  danger: '保存失败，请检查网络后重试。',
}

export default defineDemo({
  title: '提示',
  group: '反馈',
  order: 120,
  controls: { type: Object.keys(messages) },
  content: ({ type }) => messages[type as keyof typeof messages],
})
