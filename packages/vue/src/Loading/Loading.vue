<script setup lang="ts">
import PSpinner from '../Spinner/Spinner.vue'

const { active = true, label = '加载中' } = defineProps<{ active?: boolean; label?: string }>()
</script>

<template>
  <div class="p-loading" :aria-busy="active">
    <div :inert="active"><slot /></div>
    <div v-if="active" class="p-loading-mask"><PSpinner :label="label || '加载中'" /></div>
  </div>
</template>
