export const cronPresets = [
  ['每5分钟', '*/5 * * * *'],
  ['每小时', '0 * * * *'],
  ['每天9点', '0 9 * * *'],
  ['工作日9点', '0 9 * * 1-5'],
] as const

const definitions = [
  ['秒', 0, 59], ['分钟', 0, 59], ['小时', 0, 23],
  ['日', 1, 31], ['月', 1, 12], ['星期', 0, 7],
] as const

type Precision = 'minute' | 'second'

export function detectPrecision(value: string, previous: Precision = 'minute'): Precision {
  const count = value.match(/\S+/g)?.length ?? 0
  if (count === 0 || count === 5) return 'minute'
  if (count === 6) return 'second'
  return previous
}

export function describeCron(value: string, precision: Precision, automatic: boolean) {
  const order = precision === 'second' ? definitions : definitions.slice(1)
  const hint = order.map(([name, min, max]) => `${name} ${min}–${max}`).join(' · ')
  const tokens = Array.from(value.matchAll(/\S+/g))
  const editable = tokens.length === order.length
  const fields = order.map(([name, min, max], index) => {
    const match = tokens[index]
    const token = match?.[0] ?? ''
    return { name, min, max, token, offset: match?.index ?? 0, error: editable ? validate(token, name, min, max) : '' }
  })
  const error = editable ? fields.find(field => field.error)?.error ?? ''
    : `需要 ${automatic ? '5 或 6' : order.length} 个以空格分隔的字段，当前有 ${tokens.length} 个。`
  return { hint, error, fields, editable, summary: error ? '' : summarize(fields) }
}

function validate(token: string, name: string, min: number, max: number) {
  const items = token.split(',')
  for (const item of items) {
    const match = /^(\*|([0-9]+)(?:-([0-9]+))?)(?:\/([0-9]+))?$/.exec(item)
    if (!match) return `${name}格式错误，请使用数字、范围、列表或 *。`
    const [, base, start, end, step] = match
    if (base === '*' && items.length > 1) return `${name}列表中不能包含 *。`
    if (start && (+start < min || +start > max || (end && (+end < min || +end > max)))) {
      return `${name}必须在 ${min}–${max} 之间。`
    }
    if (end && +end < Number(start)) return `${name}范围的终点不能小于起点。`
    if (step && start && !end) return `${name}步长只能用于 * 或范围。`
    const width = max - min + 1
    if (step && (+step < 1 || +step > width)) return `${name}步长必须在 1–${width} 之间。`
  }
  return ''
}

type Field = ReturnType<typeof describeCron>['fields'][number]
const days = '日一二三四五六日'

function summarize(fields: { name: string, token: string }[]): string {
  const tokens = fields.map(field => field.token)
  const second = tokens.length === 6 ? tokens.shift() : undefined
  const [minute, hour, day, month, week] = tokens as [string, string, string, string, string]
  const daily = week === '*' || /^0+-0*7$/.test(week)
  const constraints = () => '字段约束：' + fields.map(field => `${field.name} ${field.token}`).join(' · ')
  if (day !== '*' || month !== '*') return constraints()
  const pad = (n: string) => String(Number(n)).padStart(2, '0')
  if (daily && hour === '*') {
    if (minute === '*' && second && /^\*(\/\d+)?$/.test(second)) {
      if (second === '*') return '每秒'
      const step = Number(second.slice(2))
      return 60 % step === 0 ? `每 ${step} 秒` : `每分钟从 0 秒起，步长 ${step} 秒`
    }
    if (!second || Number(second) === 0) {
      if (minute === '*') return '每分钟'
      if (Number(minute) === 0) return '每小时整点'
      if (minute.startsWith('*/')) {
        const step = Number(minute.slice(2))
        return 60 % step === 0 ? `每 ${step} 分钟` : `每小时从 0 分起，步长 ${step} 分钟`
      }
    }
  }
  if (![hour, minute, second ?? '0'].every(n => /^\d+$/.test(n))) return constraints()
  const time = `${pad(hour)}:${pad(minute)}${second ? ':' + pad(second) : ''}`
  if (daily) return `每天 ${time}`
  const range = /^(\d+)(?:-(\d+))?$/.exec(week)
  if (!range) return constraints()
  const start = Number(range[1])
  const end = Number(range[2] ?? start)
  return `每周${days[start]}${end === start ? '' : '至周' + days[end]} ${time}`
}

export const modes = ['每值', '指定', '范围', '间隔', '多选'] as const

export function editField(field: Field) {
  const { token, min, max, error } = field
  const [base, step] = token.split('/')
  const [first, last] = (base ?? '').split('-')
  const list = token.split(',').map(Number)
  const mode = error ? null : token.includes(',') ? list.every(Number.isInteger) ? '多选' : null
    : step ? '间隔' : last ? '范围' : base === '*' ? '每值' : '指定'
  const values = Array.from({ length: max - min + 1 }, (_, i) => min + i)
  return {
    field, values, mode: mode as typeof modes[number] | null,
    start: !error && Number.isInteger(Number(first)) ? Number(first) : min,
    end: !error && last && !token.includes(',') ? Number(last) : max,
    step: !error && step && !token.includes(',') ? Number(step) : 1,
    bounded: mode === '间隔' && base !== '*',
    selected: mode === '多选' || mode === '指定' ? [...new Set(list)].sort((a, b) => a - b) : [],
  }
}

export type Draft = ReturnType<typeof editField>

export function toggleValue(selected: number[], value: number) {
  return selected.includes(value) ? selected.filter(n => n !== value) : [...selected, value].sort((a, b) => a - b)
}

export function optionLabel(field: Field, n: number) {
  return field.name === '星期' ? `${n} 周${days[n]}` : String(n)
}

export function preview(value: string, draft: Draft) {
  const { field, mode, start, end, step, bounded, selected, values } = draft
  const range = mode === '范围' || (mode === '间隔' && bounded)
  const base = range ? `${start}-${end}` : '*'
  const token = !mode ? field.token : mode === '多选' ? selected.join(',') : mode === '指定' ? String(start)
    : mode === '间隔' ? `${base}/${step}` : base
  const error = !mode ? '请选择模式以替换当前字段。' : range && start > end ? '终点不能小于起点。'
    : !token ? '请至少选择一个值。' : ''
  const controls = []
  if (range || mode === '指定') controls.push({ key: 'start' as const, label: range ? '起点' : '值', options: values })
  if (range) controls.push({ key: 'end' as const, label: '终点', options: values })
  if (mode === '间隔') controls.push({ key: 'step' as const, label: '步长', options: values.map((_, i) => i + 1) })
  const expression = value.slice(0, field.offset) + token + value.slice(field.offset + field.token.length)
  return { controls, expression, error }
}
