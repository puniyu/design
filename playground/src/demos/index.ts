import type { Component } from 'vue'
import * as design from '@puniyu/design'
import { extractSource } from '@/components/Demo/codegen'
import type { DemoMeta, DemoOptions } from '@/components/Demo/defineDemo'

type DemoModule = { default: DemoOptions } | { default: Component, meta: DemoMeta }
const modules = import.meta.glob<DemoModule>(['./*.{ts,vue}', '!./index.ts'], { eager: true })
const sources = import.meta.glob<string>('./*.vue', { query: '?raw', import: 'default', eager: true })

export const pages = Object.entries(modules).map(([path, module]) => {
  const name = path.slice(path.lastIndexOf('/') + 1, path.lastIndexOf('.'))
  const hash = '#' + name.toLowerCase()
  if ('meta' in module) {
    const page = { ...module.meta, name, hash, demo: module.default }
    if (module.meta.custom) return { ...page, kind: 'custom' as const }
    return { ...page, kind: 'example' as const, ...extractSource(sources[path]!) }
  }
  const { title, group, order, ...config } = module.default
  const component = design[`P${name}` as keyof typeof design & `P${string}`]
  return { title, group, order, name, hash, kind: 'auto' as const, config, component }
}).sort((a, b) => (a.order ?? Infinity) - (b.order ?? Infinity) || a.name.localeCompare(b.name))

export type CatalogPage = typeof pages[number]
