import type { HTMLAttributes } from 'react'

type Props = HTMLAttributes<HTMLElement> & { variant?: 'body' | 'reading' | 'display' | 'h1' | 'h2' | 'h3' | 'h4' }

export function PTypography({ variant = 'body', className = '', ...props }: Props) {
  const Tag = variant === 'display' ? 'h1' : variant === 'body' || variant === 'reading' ? 'p' : variant
  return <Tag {...props} className={('p-typography ' + className).trim()} data-variant={variant} />
}
