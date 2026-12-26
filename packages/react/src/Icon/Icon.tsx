import type { ComponentPropsWithRef } from 'react'

const paths = {
  check: 'M4 12L10 18L20 6',
  plus: 'M4 12H20M12 4V20',
  arrow: 'M4 12H20M13 5L20 12L13 19',
  external: 'M9 5H4V20H19V15M10 14L20 4M12 4H20V12',
}

type IconProps = Omit<ComponentPropsWithRef<'svg'>, 'name'> & {
  name?: keyof typeof paths
  size?: 'sm' | 'md' | 'lg'
  label?: string
}

export function PIcon({ name = 'check', size = 'md', label, children, className = '', ...props }: IconProps) {
  const title = label?.trim()
  return (
    <svg {...props} className={('p-icon ' + className).trim()} data-size={size} viewBox="0 0 24 24" focusable="false"
      role={title ? 'img' : undefined} aria-label={title || undefined} aria-hidden={title ? undefined : true}>
      {children ?? <path d={paths[name]} />}
    </svg>
  )
}
