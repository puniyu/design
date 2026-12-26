<template>
  <div class="p-input-cluster" role="group">
    <span v-if="$slots.prepend" class="p-input-addon"><slot name="prepend" /></span>
    <slot />
    <span v-if="$slots.append" class="p-input-addon"><slot name="append" /></span>
  </div>
</template>
