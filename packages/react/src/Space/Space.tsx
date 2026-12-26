import type { ComponentPropsWithRef } from 'react'
import { classes } from '../controlProps'

type SpaceProps = ComponentPropsWithRef<'div'> & {
  direction?: 'horizontal' | 'vertical'
  align?: 'start' | 'center' | 'end'
  gap?: number
  wrap?: boolean
}

export function PSpace({ direction = 'horizontal', align = 'center', gap = 8, wrap = false, className, style, ...props }: SpaceProps) {
  return <div {...props} className={classes('p-space', className)} data-direction={direction} data-wrap={wrap}
    style={{ gap: Math.max(0, gap), alignItems: align, ...style }} />
}
