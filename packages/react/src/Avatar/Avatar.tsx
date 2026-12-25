import { useState, type ComponentPropsWithRef } from 'react'

type AvatarProps = ComponentPropsWithRef<'span'> & {
  src?: string
  alt?: string
  size?: 'sm' | 'md' | 'lg' | number
  text?: string
}

function AvatarContent({ src, alt = '', text, children }: AvatarProps) {
  const [failed, setFailed] = useState(false)
  return src && !failed
    ? <img src={src} alt={alt} onError={() => setFailed(true)} />
    : <span role={alt ? 'img' : undefined} aria-label={alt || undefined}>{children ?? text ?? Array.from(alt)[0]}</span>
}

export function PAvatar({ src, alt, size = 'md', text, children, style, className = '', ...props }: AvatarProps) {
  const width = typeof size === 'number' ? size : `var(--p-size-${size})`
  return (
    <span {...props} className={('p-avatar ' + className).trim()} style={{ width, ...style }}>
      <AvatarContent key={src} src={src} alt={alt} text={text}>{children}</AvatarContent>
    </span>
  )
}
