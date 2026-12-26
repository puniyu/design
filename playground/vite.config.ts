import { readFile } from 'node:fs/promises'
import { transformWithOxc } from 'vite'
import { parse } from 'vue/compiler-sfc'
import vue from '@vitejs/plugin-vue'
import { defineConfig } from 'vite-plus'
import { apiPlugin } from './src/components/Playground/api/plugin'

const exampleFile = /\/src\/examples\/[^/]+\.vue$/

function extractSource(raw: string): { example: string, source: string } {
  let source = raw.replaceAll('\r\n', '\n').trim()
  const metadata = /^<script(?![^>]*\bsetup\b)[^>]*>[\s\S]*?^<\/script>\s*/m
  source = source.replace(metadata, '').replace(/^<example\b[^>]*>[\s\S]*?^<\/example>\s*/gm, '').trim()
  const start = source.indexOf('<template>') + '<template>'.length
  const end = source.lastIndexOf('</template>')
  const example = source.slice(start, end).replace(/^  /gm, '').trim()
  return { example, source }
}

export default defineConfig({
  base: './',
  plugins: [
    {
      name: 'playground-metadata',
      enforce: 'pre',
      async load(id) {
        const [file, query] = id.split('?')
        if (!new URLSearchParams(query).has('playground-meta')) return
        const { descriptor } = parse(await readFile(file, 'utf8'), { filename: file })
        if (!descriptor.script) this.error('Missing playground metadata in ' + file)
        return transformWithOxc(descriptor.script.content, file + '.ts')
      },
    },
    apiPlugin(),
    vue(),
    {
      name: 'playground-snippets',
      async transform(code, id) {
        if (!exampleFile.test(id)) return
        const raw = await readFile(id, 'utf8')
        const { descriptor } = parse(raw, { filename: id })
        if (/\bcustom\s*:\s*true\b/.test(descriptor.script?.content ?? '')) return
        return code + '\nexport const snippets = ' + JSON.stringify(extractSource(raw))
      },
      handleHotUpdate({ file, server, modules }) {
        if (!exampleFile.test(file)) return
        const affected = new Set(modules)
        for (const mod of server.moduleGraph.getModulesByFile(file) ?? []) {
          if (mod.id === file || mod.id?.includes('playground-meta')) affected.add(mod)
        }
        return [...affected]
      },
    },
    {
      name: 'playground-examples',
      transform(code, id) {
        const query = new URLSearchParams(id.split('?')[1])
        if (!query.has('vue') || query.get('type') !== 'example') return
        const framework = query.get('framework')
        if (!framework || framework === 'vue') this.error('Expected a non-Vue example framework')
        const variant = query.get('variant') ?? 'default'
        return `export default component => {
          const examples = component.examples ??= Object.create(null)
          const blocks = examples[${JSON.stringify(framework)}] ??= Object.create(null)
          blocks[${JSON.stringify(variant)}] = ${JSON.stringify(code.trim())}
        }`
      },
    },
  ],
  resolve: {
    tsconfigPaths: true
  },
  server: {
    port: 10721
  }
})
