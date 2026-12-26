<script setup lang="ts">
import PSpinner from '../Spinner/Spinner.vue'
import { useI18n } from '../i18n'

const { t } = useI18n()
const { active = true, label } = defineProps<{ active?: boolean; label?: string }>()
</script>

<template>
  <div class="p-loading" :aria-busy="active">
    <div :inert="active"><slot /></div>
    <div v-if="active" class="p-loading-mask"><PSpinner :label="label || t('common.loading')" /></div>
  </div>
</template>
