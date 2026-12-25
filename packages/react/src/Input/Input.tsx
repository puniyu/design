import type { ReactNode } from 'react'
import { type Field, classes } from '../controlProps'

type InputProps = Omit<Field, 'prefix'> & {
  type?: 'text' | 'password' | 'email' | 'search' | 'url' | 'tel'
  prefix?: ReactNode
  suffix?: ReactNode
}

export function PInput({ type = 'text', size = 'md', prefix, suffix, className, ...props }: InputProps) {
  const input = <input {...props} className={classes('p-input', className)} type={type} data-size={size} />
  if (prefix == null && suffix == null) return input
  return <span className="p-input-group" data-size={size}>
    {prefix != null && <span inert={props.disabled}>{prefix}</span>}
    {input}
    {suffix != null && <span inert={props.disabled}>{suffix}</span>}
  </span>
}
