import { type ComponentPropsWithRef } from 'react'

type SkeletonProps = ComponentPropsWithRef<'div'> & { lines?: number; circle?: boolean; radius?: string }

export function PSkeleton({ lines = 1, circle = false, radius = '6px', style, className = '', ...props }: SkeletonProps) {
  return (
    <div {...props} className={('p-skeleton ' + className).trim()} aria-hidden="true" data-circle={circle} style={{ borderRadius: circle ? '50%' : radius, ...style }}>
      {Array.from({ length: circle ? 1 : Number.isFinite(lines) ? lines : 0 }, (_, line) => <span key={line} />)}
    </div>
  )
}
