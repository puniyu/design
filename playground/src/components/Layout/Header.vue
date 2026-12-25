<script setup lang="ts">
import sakura from '@/assets/sakura.svg'
import ThemeSwitch from './ThemeSwitch.vue'
</script>

<template>
  <header>
    <div class="container brand">
      <img :src="sakura" alt="" width="32" height="32">
      <strong>Puniyu Design</strong>
      <span>游乐场</span>
      <ThemeSwitch />
    </div>
  </header>
</template>

<style scoped>
header { background: var(--surface); border-bottom: 1px solid var(--line); }
.brand { display: flex; align-items: center; gap: 8px; min-height: 64px; }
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
