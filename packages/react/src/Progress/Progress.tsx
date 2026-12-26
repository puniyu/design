import { type ComponentPropsWithRef } from 'react'
import { useI18n } from '../i18n'

type ProgressProps = ComponentPropsWithRef<'div'> & { value?: number; indeterminate?: boolean; label?: string }

export function PProgress({ value, indeterminate, label, className = '', ...props }: ProgressProps) {
  const { t } = useI18n()
  const status = label || (t(indeterminate ? 'display.processing' : 'display.progress'))
  const percent = indeterminate ? undefined : Math.min(100, Math.max(0, value || 0))
  return (
    <div {...props} className={('p-progress ' + className).trim()} role="progressbar" aria-label={status} aria-busy={indeterminate || undefined} aria-valuenow={percent} aria-valuemin={0} aria-valuemax={100}>
      <div className="p-progress-track" data-indeterminate={indeterminate || undefined}>
        <div style={percent === undefined ? undefined : { width: percent + '%' }} />
      </div>
      {percent === undefined ? status : percent + '%'}
    </div>
  )
}
