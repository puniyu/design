import type { Component } from 'vue'
import { extractSource, type Examples, type PlaygroundMeta } from '@/components/Playground/definePlayground'

type ExampleModule = { default: Component & { examples?: Examples }, meta: PlaygroundMeta }
const modules = import.meta.glob<ExampleModule>('./*.vue', { eager: true })
const sources = import.meta.glob<string>('./*.vue', { query: '?raw', import: 'default', eager: true })

export const pages = Object.entries(modules).map(([path, { default: demo, meta }]) => {
  const name = path.slice(2, -4)
  const hash = '#' + name.toLowerCase()
  const snippets = meta.custom ? {} : extractSource(sources[path]!)
  return { ...meta, name, hash, demo, examples: demo.examples ?? {}, snippets }
}).sort((a, b) => a.order - b.order || a.name.localeCompare(b.name))

export type CatalogPage = typeof pages[number]
