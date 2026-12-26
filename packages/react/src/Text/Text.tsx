import { type HTMLAttributes, useRef, useState } from 'react'
import { useI18n } from '../i18n'

type Props = HTMLAttributes<HTMLSpanElement> & {
  variant?: 'body' | 'compact' | 'control' | 'caption' | 'code'
  lines?: number
  copyable?: boolean
}

export function PText({ variant = 'body', lines = 0, copyable = false, children, className = '', ...props }: Props) {
  const { t } = useI18n()
  const content = useRef<HTMLElement>(null)
  const [expandedLines, expand] = useState(0)
  const expanded = lines > 0 && expandedLines === lines
  const [feedback, setFeedback] = useState<'' | 'display.copying' | 'common.copied' | 'common.copyFailed'>('')
  const Tag = variant === 'code' ? 'code' : 'span'
  async function copy() {
    if (feedback === 'display.copying') return
    const value = content.current?.textContent ?? ''
    setFeedback('display.copying')
    try {
      await navigator.clipboard.writeText(value)
      setFeedback('common.copied')
    } catch {
      setFeedback('common.copyFailed')
    }
  }
  return <span {...props} className={('p-text ' + className).trim()} data-variant={variant} data-limited={lines > 0 || undefined}>
    <Tag ref={content} className="p-text__value" style={lines > 0 && !expanded ? { WebkitLineClamp: lines } : undefined}>{children}</Tag>
    {lines > 0 && <button type="button" aria-expanded={expanded} onClick={() => expand(expanded ? 0 : lines)}>{t(expanded ? 'common.collapse' : 'common.expand')}</button>}
    {copyable && <button type="button" aria-disabled={feedback === 'display.copying'} onClick={copy}>{t('common.copy')}</button>}
    {copyable && <span role="status">{feedback && t(feedback)}</span>}
  </span>
}
