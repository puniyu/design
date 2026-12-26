import type { Component } from 'vue'
import type { Examples, PlaygroundMeta } from '@/components/Playground/definePlayground'

type ExampleModule = {
  default: Component & { examples?: Examples }
  snippets?: { example: string, source: string }
}
const modules = import.meta.glob<ExampleModule>('./*.vue')
const metadata = import.meta.glob<PlaygroundMeta>('./*.vue', { query: '?raw&playground-meta', import: 'meta', eager: true })

export const pages = Object.entries(metadata).map(([path, meta]) => {
  const name = path.slice(2, -4)
  const hash = '#' + name.toLowerCase()
  return { ...meta, name, hash, load: modules[path]! }
}).sort((a, b) => a.order - b.order || a.name.localeCompare(b.name))

export type CatalogPage = typeof pages[number]
