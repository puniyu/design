import vue from '@vitejs/plugin-vue'
import { defineConfig } from 'vite-plus'

export default defineConfig({
  plugins: [
    vue(),
    {
      name: 'style-declaration',
      generateBundle() {
        for (const fileName of ['style.css.d.ts', 'styles/theme.scss.d.ts']) {
          this.emitFile({ type: 'asset', fileName, source: 'export {}\n' })
        }
      },
    },
  ],
  build: {
    lib: {
      entry: 'src/index.ts',
      formats: ['es'],
      fileName: 'index',
      cssFileName: 'style',
    },
    rolldownOptions: {
      external: ['vue', '@floating-ui/dom'],
    },
  },
})
