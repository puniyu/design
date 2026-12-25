import { type ComponentPropsWithRef, type ReactNode } from 'react'

type CardProps = ComponentPropsWithRef<'div'> & { header?: ReactNode; footer?: ReactNode }

export function PCard({ header, footer, children, className = '', ...props }: CardProps) {
  return (
    <div {...props} className={('p-card ' + className).trim()}>
      {header != null && <div className="p-card__header">{header}</div>}
      <div>{children}</div>
      {footer != null && <div className="p-card__footer">{footer}</div>}
    </div>
  )
}
