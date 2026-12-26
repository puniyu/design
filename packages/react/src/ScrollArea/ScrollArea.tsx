import { useI18n } from '../i18n'
import type { ComponentPropsWithRef } from 'react'
import { classes } from '../controlProps'

type Props = ComponentPropsWithRef<'div'> & {
  axis?: 'horizontal' | 'vertical' | 'both'
  maxHeight?: string | number
  label?: string
}

export function PScrollArea({ axis = 'vertical', maxHeight = 240, label, className, style, ...props }: Props) {
  const { t } = useI18n()
  return <div role="region" aria-label={label ?? t('navigation.scrollArea')} tabIndex={0} {...props} className={classes('p-scroll-area', className)}
    data-axis={axis} style={{ maxHeight, ...style }} />
}
