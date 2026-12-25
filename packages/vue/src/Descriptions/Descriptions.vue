<script setup lang="ts" generic="T extends { label: string; value: string | number }">
defineProps<{ items: readonly T[] }>()
</script>

<template>
  <dl class="p-descriptions">
    <div v-for="(item, index) in items" :key="index">
      <dt>{{ item.label }}</dt>
      <dd><slot :item :index>{{ item.value }}</slot></dd>
    </div>
  </dl>
</template>
