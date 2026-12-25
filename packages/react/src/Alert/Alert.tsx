import { type ComponentPropsWithRef } from 'react'
import { icons } from '../icons'

type AlertProps = ComponentPropsWithRef<'div'> & { type?: keyof typeof icons }

export function PAlert({ type = 'info', children, className = '', ...props }: AlertProps) {
  return (
    <div {...props} className={('p-alert ' + className).trim()} data-type={type} role={type === 'danger' ? 'alert' : 'status'}>
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        {type !== 'warning' && <circle cx="12" cy="12" r="10" />}
        <path d={icons[type]} />
      </svg>
      <div>{children}</div>
    </div>
  )
}
