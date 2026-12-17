<script setup>
import {onBeforeUnmount, onMounted, ref} from 'vue'

// Videoadvertentie rechtsonder. Na wegklikken blijft hij weg tot de pagina opnieuw laadt.
const closed = useState('advertentie-dicht', () => false)
const open = ref(false)
let timer
onMounted(() => timer = setTimeout(() => open.value = true, 4000))
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <aside v-if="open && !closed" class="ad-corner" aria-label="Advertentie">
    <div class="ad-corner-top">
      <span>Advertentie</span>
      <button type="button" aria-label="Advertentie sluiten" @click="closed = true">×</button>
    </div>
    <AdVideo naam="ijs"/>
    <p class="ad-merk">Slurp Cola</p>
  </aside>
</template>
