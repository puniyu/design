<script setup lang="ts">
import { locale, t } from '@/locale'
import sakura from '@/assets/sakura.svg'
import ThemeSwitch from './ThemeSwitch.vue'
</script>

<template>
  <header>
    <div class="container brand">
      <img :src="sakura" alt="" width="32" height="32">
      <strong>Puniyu Design</strong>
      <span>{{ t('游乐场', 'Playground', '遊樂場', 'プレイグラウンド') }}</span>
      <select v-model="locale" :aria-label="t('语言', 'Language', '語言', '言語')">
        <option value="zh-CN">简体中文</option>
        <option value="en-US">English</option>
        <option value="zh-TW">繁體中文</option>
        <option value="ja-JP">日本語</option>
      </select>
      <ThemeSwitch />
    </div>
  </header>
</template>

<style scoped>
header { background: var(--surface); border-bottom: 1px solid var(--line); }
.brand { display: flex; flex-wrap: wrap; padding-block: 6px; box-sizing: border-box; align-items: center; gap: 8px; min-height: 64px; }
select {
  margin-left: auto;
  min-height: max(44px, var(--target));
  background: var(--surface);
  color: inherit;
  border: 1px solid var(--p-border-control);
  border-radius: 8px;
  padding-inline: 8px;
  font: inherit;
}
select:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
@media (width < 460px) {
  strong { flex: 1 0 80%; }
  select { margin-left: 0; margin-right: auto; }
}
strong { font: 700 16px/1.5 var(--p-font-heading); }
.brand span {
  color: var(--secondary);
  border-left: 1px solid var(--line);
  margin-left: 8px;
  padding-left: 16px;
}
@media (width < 540px) {
  .brand span { display: none; }
  strong { font-size: 14px; }
  .brand img { width: 24px; height: 24px; }
}
</style>
