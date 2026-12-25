import type { ComponentPropsWithRef, ReactNode } from 'react'
import { icons } from '../icons'

export type ResultProps = ComponentPropsWithRef<'div'> & {
  status?: keyof typeof icons
  title: string
  message?: string
  actions?: ReactNode
}

export function PResult({ status = 'info', title, message, children, actions, className = '', ...props }: ResultProps) {
  return (
    <div {...props} className={('p-result ' + className).trim()} data-status={status}>
      <div role="status">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
          {status !== 'warning' && <circle cx="12" cy="12" r="10" />}
          <path d={icons[status]} />
        </svg>
        <h2>{title}</h2>
        {children ?? message}
      </div>
      {actions != null && <div className="p-result__actions">{actions}</div>}
    </div>
  )
}
