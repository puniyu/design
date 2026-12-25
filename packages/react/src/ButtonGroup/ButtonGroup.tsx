import type { ComponentPropsWithRef } from 'react'
import { classes } from '../controlProps'

export function PButtonGroup({ className, ...props }: ComponentPropsWithRef<'div'>) {
  return <div {...props} role="group" className={classes('p-button-group', className)} />
}
