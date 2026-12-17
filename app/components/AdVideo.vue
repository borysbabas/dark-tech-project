<script setup>
import {onBeforeUnmount, onMounted, ref} from 'vue'

// naam: bestand in public/reclame, zonder extensie (blikje, schenken, ijs of bubbels)
defineProps({naam: {type: String, required: true}})
const base = `${useRuntimeConfig().app.baseURL}reclame/`
const video = ref(null)
let io

// Speelt alleen als hij in beeld is. Wie minder beweging wil, ziet het stilstaande beeld.
onMounted(() => {
  video.value.muted = true // zonder dit blokkeert de browser automatisch afspelen
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
  io = new IntersectionObserver(([e]) => {
    if (e.isIntersecting) e.target.play().catch(() => {})
    else e.target.pause()
  })
  io.observe(video.value)
})
onBeforeUnmount(() => io?.disconnect())
</script>

<template>
  <video ref="video" :class="['ad-video', `ad-video-${naam}`]" :src="`${base}${naam}.mp4`" :poster="`${base}${naam}.jpg`"
         muted loop playsinline preload="none" aria-hidden="true"/>
</template>
