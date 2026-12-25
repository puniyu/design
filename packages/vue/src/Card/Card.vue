<template>
  <div class="p-card">
    <div v-if="$slots.header" class="p-card__header"><slot name="header" /></div>
    <div><slot /></div>
    <div v-if="$slots.footer" class="p-card__footer"><slot name="footer" /></div>
  </div>
</template>

<style lang="scss" src="./style.scss"></style>
