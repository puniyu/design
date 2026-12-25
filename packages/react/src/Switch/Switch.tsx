import { type ChoiceProps } from '../controlProps'

export function PSwitch({ size = 'md', children, ...props }: ChoiceProps) {
  return <label className="p-switch" data-size={size}>
    <input {...props} type="checkbox" role="switch" />{children}
  </label>
}
