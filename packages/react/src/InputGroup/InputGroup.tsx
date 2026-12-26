import type { ComponentPropsWithRef, ReactNode } from 'react'
import { classes } from '../controlProps'

type InputGroupProps = ComponentPropsWithRef<'div'> & {
  prepend?: ReactNode
  append?: ReactNode
}

export function PInputGroup({ prepend, append, children, className, ...props }: InputGroupProps) {
  return <div {...props} role="group" className={classes('p-input-cluster', className)}>
    {prepend != null && <span className="p-input-addon">{prepend}</span>}
    {children}
    {append != null && <span className="p-input-addon">{append}</span>}
  </div>
}
