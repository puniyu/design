import type { ComponentPropsWithRef } from 'react'

type LinkProps = Omit<ComponentPropsWithRef<'a'>, 'target' | 'rel'> & {
  href: string
  external?: boolean
  disabled?: boolean
}

export function PLink({ href, external = false, disabled = false, className = '', onClick, tabIndex, ...props }: LinkProps) {
  return (
    <a {...props} className={('p-link ' + className).trim()} href={disabled ? undefined : href}
      role={disabled ? 'link' : undefined} aria-disabled={disabled || undefined} tabIndex={disabled ? -1 : tabIndex}
      target={external ? '_blank' : undefined} rel={external ? 'noopener noreferrer' : undefined}
      onClick={disabled ? event => event.preventDefault() : onClick} />
  )
}
