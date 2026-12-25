import { type VariantProps } from '../variantProps'

export function PBadge({ variant = 'accent', className = '', ...props }: VariantProps) {
  return <span {...props} className={('p-badge ' + className).trim()} data-variant={variant} />
}
