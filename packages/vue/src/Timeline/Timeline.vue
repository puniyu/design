<script setup lang="ts" generic="T extends { label: string; time?: string }">
defineProps<{ items: readonly T[] }>()
</script>

<template>
  <ol class="p-timeline">
    <li v-for="(item, index) in items" :key="index">
      <slot :item :index>
        <span v-if="item.time">{{ item.time }}</span>
        {{ item.label }}
      </slot>
    </li>
  </ol>
</template>
