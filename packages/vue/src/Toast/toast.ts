import type PAlert from '../Alert/Alert.vue'

export type ToastOptions = {
  type?: InstanceType<typeof PAlert>['$props']['type']
  duration?: number
}

type Notify = (message: string, options: ToastOptions) => void
let notify: Notify | undefined

export function registerToastHost(host: Notify) {
  notify = host
  return () => {
    if (notify === host) notify = undefined
  }
}

export function toast(message: string, options: ToastOptions = {}) {
  if (typeof window !== 'undefined') notify?.(message, options)
}
