import type { ReactNode } from 'react'
import { PSpinner } from '../Spinner/Spinner'

export function PLoading({ active = true, label = '加载中', children }: {
  active?: boolean; label?: string; children?: ReactNode
}) {
  return <div className="p-loading" aria-busy={active}>
    <div inert={active}>{children}</div>
    {active && <div className="p-loading-mask"><PSpinner label={label || '加载中'} /></div>}
  </div>
}
