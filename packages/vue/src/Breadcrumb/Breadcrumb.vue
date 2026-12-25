<script setup lang="ts">
const { items, separator = '/', label = '面包屑' } = defineProps<{
  items: readonly { label: string; href?: string }[]
  separator?: string
  label?: string
}>()
</script>

<template>
  <nav class="p-breadcrumb" :aria-label="label">
    <ol>
      <li v-for="(item, index) in items" :key="index">
        <span v-if="index" aria-hidden="true"><slot name="separator">{{ separator }}</slot></span>
        <span v-if="index === items.length - 1" aria-current="page">{{ item.label }}</span>
        <slot v-else :item :index>
          <a v-if="item.href" :href="item.href">{{ item.label }}</a>
          <span v-else>{{ item.label }}</span>
        </slot>
      </li>
    </ol>
  </nav>
</template>
