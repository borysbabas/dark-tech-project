<script setup>
import {ADS} from '~/lib/ads.js'

defineProps({ad: {type: String, required: true}}) // naam uit lib/ads.js
</script>

<template>
  <aside class="ad-slot" aria-label="Advertentie">
    <p class="ad-label">Advertentie</p>
    <div class="ad">
      <div class="ad-text">
        <p class="ad-merk">Slurp Cola</p>
        <p class="ad-slogan">{{ ADS[ad].slogan }}</p>
      </div>
      <AdVideo :naam="ADS[ad].video"/>
    </div>
  </aside>
</template>
