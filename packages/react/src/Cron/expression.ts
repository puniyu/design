import type { Translate } from '../../../i18n/src'

export const cronPresets = [
  ['cron.five', '*/5 * * * *'],
  ['cron.hourly', '0 * * * *'],
  ['cron.nine', '0 9 * * *'],
  ['cron.workdays', '0 9 * * 1-5'],
] as const

const definitions = [
  ['cron.second', 0, 59], ['cron.minute', 0, 59], ['cron.hour', 0, 23],
  ['cron.day', 1, 31], ['cron.month', 1, 12], ['cron.weekday', 0, 7],
] as const

type Precision = 'minute' | 'second'

export function detectPrecision(value: string, previous: Precision = 'minute'): Precision {
  const count = value.match(/\S+/g)?.length ?? 0
  if (count === 0 || count === 5) return 'minute'
  if (count === 6) return 'second'
  return previous
}

export function describeCron(value: string, precision: Precision, automatic: boolean, t: Translate) {
  const order = precision === 'second' ? definitions : definitions.slice(1)
  const hint = order.map(([name, min, max]) => `${t(name)} ${min}–${max}`).join(' · ')
  const tokens = Array.from(value.matchAll(/\S+/g))
  const editable = tokens.length === order.length
  const fields = order.map(([name, min, max], index) => {
    const match = tokens[index]
    const token = match?.[0] ?? ''
    return { name, min, max, token, offset: match?.index ?? 0, error: editable ? validate(token, t(name), min, max, t) : '' }
  })
  const error = editable ? fields.find(field => field.error)?.error ?? ''
    : t('cron.count', { count: automatic ? t('cron.auto') : order.length, actual: tokens.length })
  return { hint, error, fields, editable, summary: error ? '' : summarize(fields, t) }
}

function validate(token: string, name: string, min: number, max: number, t: Translate) {
  const items = token.split(',')
  for (const item of items) {
    const match = /^(\*|([0-9]+)(?:-([0-9]+))?)(?:\/([0-9]+))?$/.exec(item)
    if (!match) return t('cron.format', { name })
    const [, base, start, end, step] = match
    if (base === '*' && items.length > 1) return t('cron.wildcard', { name })
    if (start && (+start < min || +start > max || (end && (+end < min || +end > max)))) {
      return t('cron.limits', { name, min, max })
    }
    if (end && +end < Number(start)) return t('cron.reverse', { name })
    if (step && start && !end) return t('cron.stepBase', { name })
    const width = max - min + 1
    if (step && (+step < 1 || +step > width)) return t('cron.stepLimits', { name, width })
  }
  return ''
}

type Field = ReturnType<typeof describeCron>['fields'][number]
const days = ['cron.sun', 'cron.mon', 'cron.tue', 'cron.wed', 'cron.thu', 'cron.fri', 'cron.sat', 'cron.sun'] as const

function summarize(fields: { name: typeof definitions[number][0], token: string }[], t: Translate): string {
  const tokens = fields.map(field => field.token)
  const second = tokens.length === 6 ? tokens.shift() : undefined
  const [minute, hour, day, month, week] = tokens as [string, string, string, string, string]
  const range = /^(\d+)(?:-(\d+))?$/.exec(week)
  const start = Number(range?.[1])
  const end = Number(range?.[2] ?? start)
  const daily = week === '*' || end - start >= 6
  const constraints = () => t('cron.constraints', { fields: fields.map(field => `${t(field.name)} ${field.token}`).join(' · ') })
  if (day !== '*' || month !== '*') return constraints()
  const pad = (n: string) => String(Number(n)).padStart(2, '0')
  if (daily && hour === '*') {
    if (minute === '*' && second && /^\*(\/\d+)?$/.test(second)) {
      if (second === '*') return t('cron.eachSecond')
      const step = Number(second.slice(2))
      if (step === 1) return t('cron.eachSecond')
      return t(60 % step === 0 ? 'cron.seconds' : 'cron.secondStep', { n: step })
    }
    if (!second || Number(second) === 0) {
      if (minute === '*') return t('cron.eachMinute')
      if (Number(minute) === 0) return t('cron.onHour')
      if (minute.startsWith('*/')) {
        const step = Number(minute.slice(2))
        if (step === 1) return t('cron.eachMinute')
        return t(60 % step === 0 ? 'cron.minutes' : 'cron.minuteStep', { n: step })
      }
    }
  }
  if (![hour, minute, second ?? '0'].every(n => /^\d+$/.test(n))) return constraints()
  const time = `${pad(hour)}:${pad(minute)}${second ? ':' + pad(second) : ''}`
  const at = (period: string) => t('cron.at', { period, time })
  if (daily) return at(t('cron.daily'))
  if (!range) return constraints()
  return at(end === start ? t('cron.weekly', { day: t(days[start]!) })
    : t('cron.weeklyRange', { start: t(days[start]!), end: t(days[end]!) }))
}

export const modes = ['cron.every', 'cron.single', 'cron.range', 'cron.interval', 'cron.multiple'] as const

export function editField(field: Field) {
  const { token, min, max, error } = field
  const [base, step] = token.split('/')
  const [first, last] = (base ?? '').split('-')
  const list = token.split(',').map(Number)
  const mode = error ? null : token.includes(',') ? list.every(Number.isInteger) ? 'cron.multiple' : null
    : step ? 'cron.interval' : last ? 'cron.range' : base === '*' ? 'cron.every' : 'cron.single'
  const values = Array.from({ length: max - min + 1 }, (_, i) => min + i)
  return {
    field, values, mode: mode as typeof modes[number] | null,
    start: !error && Number.isInteger(Number(first)) ? Number(first) : min,
    end: !error && last && !token.includes(',') ? Number(last) : max,
    step: !error && step && !token.includes(',') ? Number(step) : 1,
    bounded: mode === 'cron.interval' && base !== '*',
    selected: mode === 'cron.multiple' || mode === 'cron.single' ? [...new Set(list)].sort((a, b) => a - b) : [],
  }
}

export type Draft = ReturnType<typeof editField>

export function toggleValue(selected: number[], value: number) {
  return selected.includes(value) ? selected.filter(n => n !== value) : [...selected, value].sort((a, b) => a - b)
}

export function optionLabel(field: Field, n: number, t: Translate) {
  return field.name === 'cron.weekday' ? `${n} ${t(days[n]!)}` : String(n)
}

export function preview(value: string, draft: Draft, t: Translate) {
  const { field, mode, start, end, step, bounded, selected, values } = draft
  const range = mode === 'cron.range' || (mode === 'cron.interval' && bounded)
  const base = range ? `${start}-${end}` : '*'
  const token = !mode ? field.token : mode === 'cron.multiple' ? selected.join(',') : mode === 'cron.single' ? String(start)
    : mode === 'cron.interval' ? `${base}/${step}` : base
  const error = !mode ? t('cron.choose') : range && start > end ? t('cron.order')
    : !token ? t('cron.required') : ''
  const controls = []
  if (range || mode === 'cron.single') controls.push({ key: 'start' as const, label: range ? t('cron.start') : t('cron.value'), options: values })
  if (range) controls.push({ key: 'end' as const, label: t('cron.end'), options: values })
  if (mode === 'cron.interval') controls.push({ key: 'step' as const, label: t('cron.step'), options: values.map((_, i) => i + 1) })
  const expression = value.slice(0, field.offset) + token + value.slice(field.offset + field.token.length)
  return { controls, expression, error }
}
