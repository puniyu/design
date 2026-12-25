import { type ComponentPropsWithRef, type ReactNode } from 'react'

type EmptyProps = ComponentPropsWithRef<'div'> & { message?: string; action?: ReactNode }

export function PEmpty({ message = '暂无数据', action, children, className = '', ...props }: EmptyProps) {
  return (
    <div {...props} className={('p-empty ' + className).trim()}>
      <div>{children ?? message}</div>
      {action != null && <div className="p-empty__action">{action}</div>}
    </div>
  )
}
