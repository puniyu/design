import { existsSync, readFileSync, readdirSync } from 'node:fs'
import { basename, dirname, join, resolve } from 'node:path'
import ts from 'typescript'
import type { Plugin } from 'vite'
import { dartKeys, flutter } from './flutter'
import { nsh, rustKeys } from './nsh'
import { react } from './react'
import { vue } from './vue'

const root = join(import.meta.dirname, '../../../../../packages')
const prefix = '\0component-api:'
const sources = ['vue/src', 'react/src', 'flutter/lib/src', 'nsh/src'].map(dir => join(root, dir))
const supported = /\.(vue|tsx?|dart|rs)$/

function createIndex() {
  const files = new Map<string, { source: string, keys: string[], imports: string[] }>()
  const paths = new Map<string, Set<string>>()
  const dependencies = new Map<string, Set<string>>()
  let program: ts.Program | undefined
  let dirty = true

  function update(path: string, removed = false) {
    const previous = files.get(path)
    for (const key of previous?.keys ?? []) paths.get(key)?.delete(path)
    files.delete(path)
    if (path.startsWith(sources[1])) dirty = true
    const changed = new Set([path, ...previous?.keys ?? []])
    if (removed || !existsSync(path)) return changed
    const source = readFileSync(path, 'utf8')
    const keys = path.endsWith('.dart') ? dartKeys(source) : path.endsWith('.rs') ? rustKeys(source)
      : [basename(path)]
    const imports = /\.(vue|tsx?)$/.test(path) ? ts.preProcessFile(source).importedFiles
      .filter(file => file.fileName.startsWith('.'))
      .map(file => resolve(dirname(path), file.fileName)) : []
    files.set(path, { source, keys, imports })
    for (const key of keys) {
      const matches = paths.get(key) ?? new Set<string>()
      matches.add(path)
      paths.set(key, matches)
      changed.add(key)
    }
    return changed
  }

  for (const dir of sources) {
    for (const file of readdirSync(dir, { recursive: true, encoding: 'utf8' })) {
      if (supported.test(file)) update(join(dir, file))
    }
  }

  function load(id: string, watch?: (path: string) => void) {
    const name = id.slice(prefix.length)
    const deps = new Set<string>()
    dependencies.set(id, deps)
    function track(path: string) {
      if (deps.has(path)) return
      deps.add(path)
      const file = files.get(path)
      if (!file) return
      watch?.(path)
      for (const target of file.imports) {
        for (const suffix of ['', '.ts', '.tsx', '/index.ts', '/index.tsx']) {
          track(target + suffix)
          if (files.has(target + suffix)) break
        }
      }
    }
    function lookup(key: string) {
      deps.add(key)
      return Array.from(paths.get(key) ?? [], path => {
        track(path)
        return files.get(path)!.source
      })
    }
    if (!program || dirty) {
      const roots = [...files.keys()].filter(path => path.endsWith('.tsx'))
      program = ts.createProgram(roots, { strict: true, target: ts.ScriptTarget.ESNext, module: ts.ModuleKind.ESNext, moduleResolution: ts.ModuleResolutionKind.Bundler, jsx: ts.JsxEmit.ReactJSX }, undefined, program)
      dirty = false
    }
    const reactKey = name + '.tsx'
    const reactPath = paths.get(reactKey)?.values().next().value
    lookup(reactKey)
    return JSON.stringify({
      vue: vue(lookup(name + '.vue')[0] ?? '', name),
      react: reactPath ? react(program, reactPath, name) : [],
      flutter: flutter(lookup, name),
      nsh: nsh(lookup, name),
    })
  }
  return { load, update, dependencies }
}

export function apiPlugin(): Plugin {
  let index: ReturnType<typeof createIndex> | undefined
  let dev = false
  return {
    name: 'playground-api',
    enforce: 'pre',
    buildStart() { index = undefined },
    configureServer(server) {
      dev = true
      server.watcher.add(sources)
    },
    hotUpdate({ file, type, modules }) {
      if (!index || !supported.test(file) || !sources.some(dir => file.startsWith(dir + '/'))) return
      const changed = index.update(file, type === 'delete')
      const updates = new Set(modules)
      for (const [id, deps] of index.dependencies) {
        if (![...changed].some(key => deps.has(key))) continue
        const mod = this.environment.moduleGraph.getModuleById(id)
        if (mod) updates.add(mod)
      }
      return [...updates]
    },
    resolveId(id) {
      if (id.endsWith('.vue?component-api')) return prefix + basename(id.split('?')[0], '.vue')
    },
    load(id) {
      if (!id.startsWith(prefix)) return
      index ??= createIndex()
      if (!dev) return 'export default ' + index.load(id, path => this.addWatchFile(path))
      return `import { shallowReactive } from 'vue'
const data = import.meta.hot?.data.api ?? shallowReactive({})
Object.assign(data, ${index.load(id)})
if (import.meta.hot) {
  import.meta.hot.data.api = data
  import.meta.hot.accept()
}
export default data`
    },
  }
}
