import { type VariantProps } from '../variantProps'

export function PTag({ variant = 'neutral', className = '', ...props }: VariantProps) {
  return <span {...props} className={('p-tag ' + className).trim()} data-variant={variant} />
}
