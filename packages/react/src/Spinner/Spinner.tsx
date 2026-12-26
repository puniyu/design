import { type ComponentPropsWithRef } from 'react'
import { useI18n } from '../i18n'

type SpinnerProps = ComponentPropsWithRef<'span'> & { label?: string; size?: 'sm' | 'md' | 'lg' }

export function PSpinner({ label, size = 'md', className = '', ...props }: SpinnerProps) {
  const { t } = useI18n()
  return (
    <span {...props} className={('p-spinner ' + className).trim()} data-size={size} role="status">
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeDasharray="42 15" />
      </svg>
      {label ?? t('common.loading')}
    </span>
  )
}
