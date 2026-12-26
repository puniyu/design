import type { normalizeControls, Values } from './definePlayground'

type Fields = ReturnType<typeof normalizeControls>

export function sharedValues(fields: Fields, text: string | undefined, input: unknown) {
  const result: Values = {}
  if (!input || typeof input !== 'object' || Array.isArray(input)) return result
  const data = input as Record<string, unknown>
  for (const field of text === undefined ? fields : [...fields, { key: 'text', value: text }]) {
    const { key, value } = field
    if (!Object.hasOwn(data, key) || /password|passwd|secret|token|api[-_]?key|credential|file|blob|base64|密码|密碼/i.test(key)) continue
    const next = data[key]
    if ('options' in field && field.options) {
      if ((typeof next === 'string' || typeof next === 'number') && field.options.includes(next)) result[key] = next
    } else if (typeof next === typeof value) {
      if (typeof next === 'boolean') result[key] = next
      if (typeof next === 'string' && next.length <= 512 && !/^\s*(data|blob|file):/i.test(next)) result[key] = next
      if (typeof next === 'number' && Number.isFinite(next)) {
        if ('range' in field && field.range && (!Number.isInteger(next) || next < field.range.min || next > field.range.max)) continue
        result[key] = next
      }
    }
  }
  return result
}

export function readShare(page: string) {
  const url = new URL(location.href)
  const raw = url.searchParams.get('playground')
  if (raw === null) return
  if (raw.length <= 8192) {
    try {
      const data: unknown = JSON.parse(raw)
      if (data && typeof data === 'object' && 'page' in data && data.page === page && 'values' in data) {
        return { values: data.values, preset: 'preset' in data ? data.preset : undefined }
      }
    } catch {}
  }
  url.searchParams.delete('playground')
  history.replaceState(history.state, '', url)
}
