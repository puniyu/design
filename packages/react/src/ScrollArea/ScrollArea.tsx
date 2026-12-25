import type { ComponentPropsWithRef } from 'react'
import { classes } from '../controlProps'

type Props = ComponentPropsWithRef<'div'> & {
  axis?: 'horizontal' | 'vertical' | 'both'
  maxHeight?: string | number
  label?: string
}

export function PScrollArea({ axis = 'vertical', maxHeight = 240, label = '滚动区域', className, style, ...props }: Props) {
  return <div role="region" aria-label={label} tabIndex={0} {...props} className={classes('p-scroll-area', className)}
    data-axis={axis} style={{ maxHeight, ...style }} />
}
