import type { ComponentProps } from 'react'
import { classes } from '../controlProps'
import { PRadioGroup } from '../RadioGroup/RadioGroup'

export function PSegmented<T extends string | number>({ className, ...props }:
  ComponentProps<typeof PRadioGroup<T>>) {
  return <PRadioGroup<T> {...props} className={classes('p-segmented', className)} />
}
