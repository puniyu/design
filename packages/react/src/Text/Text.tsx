import { type HTMLAttributes, useRef, useState } from 'react'

type Props = HTMLAttributes<HTMLSpanElement> & {
  variant?: 'body' | 'compact' | 'control' | 'caption' | 'code'
  lines?: number
  copyable?: boolean
}

export function PText({ variant = 'body', lines = 0, copyable = false, children, className = '', ...props }: Props) {
  const content = useRef<HTMLElement>(null)
  const [expandedLines, expand] = useState(0)
  const expanded = lines > 0 && expandedLines === lines
  const [feedback, setFeedback] = useState('')
  const Tag = variant === 'code' ? 'code' : 'span'
  async function copy() {
    if (feedback === '复制中') return
    const value = content.current?.textContent ?? ''
    setFeedback('复制中')
    try {
      await navigator.clipboard.writeText(value)
      setFeedback('已复制')
    } catch {
      setFeedback('复制失败')
    }
  }
  return <span {...props} className={('p-text ' + className).trim()} data-variant={variant} data-limited={lines > 0 || undefined}>
    <Tag ref={content} className="p-text__value" style={lines > 0 && !expanded ? { WebkitLineClamp: lines } : undefined}>{children}</Tag>
    {lines > 0 && <button type="button" aria-expanded={expanded} onClick={() => expand(expanded ? 0 : lines)}>{expanded ? '收起' : '展开'}</button>}
    {copyable && <button type="button" aria-disabled={feedback === '复制中'} onClick={copy}>复制</button>}
    {copyable && <span role="status">{feedback}</span>}
  </span>
}
