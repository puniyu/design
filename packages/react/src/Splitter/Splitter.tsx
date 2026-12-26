import { useI18n } from '../i18n'
import { useRef, type ComponentPropsWithRef, type KeyboardEvent, type PointerEvent, type ReactNode } from 'react'
import { classes } from '../controlProps'

type Props = Omit<ComponentPropsWithRef<'div'>, 'children'> & {
  axis?: 'horizontal' | 'vertical'
  min?: number
  max?: number
  label?: string
  value: number
  onValueChange: (value: number) => void
  first: ReactNode
  second: ReactNode
}

export function PSplitter({ axis = 'horizontal', min = 0, max = 100, label,
  value, onValueChange, first, second, className, ...props }: Props) {
  const { t } = useI18n()
  const vertical = axis === 'vertical'
  const lower = Math.max(0, Math.min(100, Number.isNaN(min) ? 0 : min))
  const upper = Math.max(lower, Math.min(100, Number.isNaN(max) ? 100 : max))
  const clamp = (next: number) => Math.max(lower, Math.min(upper, next || 0))
  const position = clamp(value)
  const drag = useRef({ origin: 0, position: 0, length: 0 })

  function update(next: number) {
    const bounded = clamp(next)
    if (bounded !== position) onValueChange(bounded)
  }

  function start(event: PointerEvent<HTMLDivElement>) {
    if (!event.isPrimary || event.button !== 0) return
    const handle = event.currentTarget
    const dimension = vertical ? 'height' : 'width'
    const length = handle.parentElement!.getBoundingClientRect()[dimension] - handle.getBoundingClientRect()[dimension]
    if (length <= 0) return
    handle.setPointerCapture(event.pointerId)
    drag.current = { origin: vertical ? event.clientY : event.clientX, position, length }
  }

  function move(event: PointerEvent<HTMLDivElement>) {
    if (!event.isPrimary || !event.currentTarget.hasPointerCapture(event.pointerId)) return
    const { origin, position, length } = drag.current
    update(position + Math.round(((vertical ? event.clientY : event.clientX) - origin) * 100 / length))
  }

  function keydown(event: KeyboardEvent) {
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const { key } = event
    if (key === 'Home') update(lower)
    else if (key === 'End') update(upper)
    else if (key === (vertical ? 'ArrowUp' : 'ArrowLeft')) update(position - 1)
    else if (key === (vertical ? 'ArrowDown' : 'ArrowRight')) update(position + 1)
    else return
    event.preventDefault()
  }

  return <div {...props} className={classes('p-splitter', className)} data-axis={axis}>
    <div className="p-splitter__pane" style={{ flexGrow: position }}>{first}</div>
    <div className="p-splitter__handle" role="separator" tabIndex={0} aria-label={label ?? t('navigation.splitter')}
      aria-orientation={vertical ? 'horizontal' : 'vertical'} aria-valuemin={lower} aria-valuemax={upper}
      aria-valuenow={position} aria-valuetext={position + '%'}
      onPointerDown={start} onPointerMove={move} onKeyDown={keydown} />
    <div className="p-splitter__pane" style={{ flexGrow: 100 - position }}>{second}</div>
  </div>
}
