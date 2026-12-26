import { nextTick, type Ref } from 'vue'

export function restoreValue(model: Ref<string | number | null>) {
  return async (event: Event) => {
    if ((event as InputEvent).isComposing) return
    const field = event.currentTarget as HTMLInputElement | HTMLTextAreaElement
    const proposed = field.value
    await nextTick()
    if (!field.isConnected || field.value !== proposed) return
    const accepted = String(model.value ?? '')
    if (field.type === 'number' && proposed && Number(proposed) === model.value) return
    if (accepted === proposed) return
    const caret = field.matches(':focus') ? field.selectionStart : null
    field.value = accepted
    if (caret === null) return
    const type = (event as InputEvent).inputType
    const offset = type?.endsWith('Forward') ? 0 : accepted.length - proposed.length
    const position = Math.max(0, Math.min(caret + offset, accepted.length))
    field.setSelectionRange(position, position)
  }
}
