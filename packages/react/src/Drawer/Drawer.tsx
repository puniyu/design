import { renderContent } from '../overlay/content'
import { PDialog, type DialogProps } from '../Dialog/Dialog'

export function PDrawer({ side = 'right', className = '', children, ...props }: DialogProps & {
  side?: 'left' | 'right' | 'top' | 'bottom'
}) {
  return <PDialog {...props} className={('p-drawer ' + className).trim()} data-side={side}>
    {close => <div className="p-drawer-body">{renderContent(children, close)}</div>}
  </PDialog>
}
