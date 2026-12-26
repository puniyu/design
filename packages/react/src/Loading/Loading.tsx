import type { ReactNode } from 'react'
import { PSpinner } from '../Spinner/Spinner'
import { useI18n } from '../i18n'

export function PLoading({ active = true, label, children }: {
  active?: boolean; label?: string; children?: ReactNode
}) {
  const { t } = useI18n()
  return <div className="p-loading" aria-busy={active}>
    <div inert={active}>{children}</div>
    {active && <div className="p-loading-mask"><PSpinner label={label || t('common.loading')} /></div>}
  </div>
}
