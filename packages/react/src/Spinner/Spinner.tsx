import { type ComponentPropsWithRef } from 'react'

type SpinnerProps = ComponentPropsWithRef<'span'> & { label?: string; size?: 'sm' | 'md' | 'lg' }

export function PSpinner({ label = '加载中', size = 'md', className = '', ...props }: SpinnerProps) {
  return (
    <span {...props} className={('p-spinner ' + className).trim()} data-size={size} role="status">
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeDasharray="42 15" />
      </svg>
      {label}
    </span>
  )
}
