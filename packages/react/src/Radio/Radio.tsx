import { type ChoiceProps } from '../controlProps'

export function PRadio({ size = 'md', children, ...props }: ChoiceProps) {
  return <label className="p-radio" data-size={size}>
    <input {...props} type="radio" />{children}
  </label>
}
