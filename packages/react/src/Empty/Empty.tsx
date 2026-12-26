import { type ComponentPropsWithRef, type ReactNode } from 'react'
import { useI18n } from '../i18n'

type EmptyProps = ComponentPropsWithRef<'div'> & { message?: string; action?: ReactNode }

export function PEmpty({ message, action, children, className = '', ...props }: EmptyProps) {
  const { t } = useI18n()
  return (
    <div {...props} className={('p-empty ' + className).trim()}>
      <div>{children ?? message ?? t('common.empty')}</div>
      {action != null && <div className="p-empty__action">{action}</div>}
    </div>
  )
}
