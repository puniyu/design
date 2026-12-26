import type { MouseEvent } from 'react'

function open(event: MouseEvent<HTMLSpanElement>) {
  event.preventDefault()
  const input = event.currentTarget.previousElementSibling as HTMLInputElement
  if (input.disabled || input.readOnly) return
  input.focus()
  try {
    if (input.showPicker) input.showPicker()
    else input.click()
  } catch {
    input.click()
  }
}

export function PickerIndicator({ type }: { type: 'date' | 'time' }) {
  return <span aria-hidden="true" onMouseDown={event => event.preventDefault()} onClick={open}>
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">
      {type === 'date' ? <>
        <rect x="3" y="5" width="18" height="16" rx="2" /><path d="M7 3v4m10-4v4M3 10h18" />
      </> : <>
        <circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" />
      </>}
    </svg>
  </span>
}
