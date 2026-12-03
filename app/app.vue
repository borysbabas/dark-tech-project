<script setup>
import {shallowRef} from 'vue'

const glove = shallowRef(null) // the loaded 3D scene, shared with the buy section for its still
const route = useRoute()
</script>

<template>
  <header class="nav">
    <div class="nav-in">
      <a class="brand" href="/"><img src="/logo.svg" alt="" width="26" height="26">Greep</a>
      <nav class="nav-links" aria-label="Pagina">
        <NuxtLink to="/#zo-werkt-het">Zo werkt het</NuxtLink>
        <NuxtLink to="/#functies">Functies</NuxtLink>
        <NuxtLink to="/#specs">Specificaties</NuxtLink>
        <NuxtLink to="/#vragen">Vragen</NuxtLink>
        <NuxtLink to="/recommendation">Recommendaties</NuxtLink>
      </nav>
      <a class="btn btn-sm" href="#kopen">Reserveer</a>
    </div>
  </header>

  <NuxtPage />

  <footer class="foot">
    <div class="wrap foot-in">
      <p class="brand"><img src="/logo.svg" alt="" width="26" height="26">Greep</p>
      <p class="muted">Beweging met vertrouwen.</p>
      <p class="fine">© 2026 Greep. Handmodel: WebXR generic-hand, © 2019 Amazon, <a href="/models/LICENSE-hand.txt">MIT-licentie</a>.
      </p>
    </div>
  </footer>
</template>
