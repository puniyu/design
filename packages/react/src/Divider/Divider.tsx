import { type ComponentPropsWithRef } from 'react'

type DividerProps = ComponentPropsWithRef<'hr'> & { orientation?: 'horizontal' | 'vertical' }

export function PDivider({ orientation = 'horizontal', className = '', ...props }: DividerProps) {
  return <hr {...props} className={('p-divider ' + className).trim()} aria-orientation={orientation} />
}
