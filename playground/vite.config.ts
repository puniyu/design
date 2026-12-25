import vue from '@vitejs/plugin-vue'
import { defineConfig } from 'vite-plus'

export default defineConfig({
  base: './',
  plugins: [
    vue(),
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
