import { createApp } from 'vue'
import { createI18n } from '@puniyu/design/vue'
import { locale } from '@/locale'
import App from '@/App.vue'
import '@puniyu/design/style.scss'
import '@/styles/index.css'

createApp(App).use(createI18n({ locale })).mount('#app')
