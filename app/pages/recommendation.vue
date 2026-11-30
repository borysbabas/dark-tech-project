<script setup>
import { useRecommendationPage } from '~/lib/recommendationPage.js'

useHead({
  title: 'Vanuit de zorg — Greep',
  htmlAttrs: { lang: 'nl' },
})

const {
  perspectives,
  filters,
  filter,
  visiblePerspectives,
  bannerPerspectives,
  slide,
  activePerspective,
  hovered,
  focused,
  closeButton,
  modalOpen,
  autoplayPaused,
  moveSlide,
  closeDialog,
  onBannerFocusOut,
} = useRecommendationPage()
</script>

<template>
  <div id="top" class="rec-page">
    <a class="rec-skip-link" href="#inhoud">Naar de inhoud</a>

    <main id="inhoud" class="rec-width">
      <section class="rec-hero">
        <div class="rec-eyebrow"><span />Een blik vanuit de zorg</div>
        <div class="rec-hero-layout">
          <h1>Meer dan techniek.<br />Een menselijk perspectief<span>.</span></h1>
          <div class="rec-hero-intro">
            <p>
              Wat kan Greep betekenen in het dagelijks leven? We geven ruimte aan de blik van artsen
              en therapeuten.
            </p>
            <a class="rec-text-link" href="#perspectieven">
              Ontdek de perspectieven
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-6-6 6 6-6 6" /></svg>
            </a>
          </div>
        </div>
      </section>

      <section
        class="rec-banner"
        aria-label="Perspectieven van zorgprofessionals"
        aria-roledescription="carrousel"
        @mouseenter="hovered = true"
        @mouseleave="hovered = false"
        @focusin="focused = true"
        @focusout="onBannerFocusOut"
      >
        <div class="rec-banner-copy">
          <div class="rec-eyebrow"><span />De mens achter de expertise</div>
          <div :aria-live="autoplayPaused ? 'polite' : 'off'" aria-atomic="true">
            <figure
              :key="slide"
              class="rec-banner-slide"
              role="group"
              aria-roledescription="dia"
              :aria-label="`${slide + 1} van ${bannerPerspectives.length}`"
            >
              <blockquote>“{{ bannerPerspectives[slide].quote }}”</blockquote>
              <figcaption>
                <strong>{{ bannerPerspectives[slide].title }}</strong>
                <!-- <span>Voorbeeldcitaat · geen echte aanbeveling</span> -->
              </figcaption>
            </figure>
          </div>
          <div class="rec-banner-controls">
            <div class="rec-banner-dots" role="group" aria-label="Kies een perspectief">
              <button
                v-for="(item, index) in bannerPerspectives"
                :key="item.field"
                :class="{ active: index === slide }"
                :aria-label="`Toon perspectief ${index + 1}: ${item.title}`"
                :aria-pressed="index === slide"
                @click="slide = index"
              >
                <span />
              </button>
            </div>
            <div class="rec-banner-playback">
              <button aria-label="Vorig perspectief" @click="moveSlide(-1)">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 12H4m6 6-6-6 6-6" /></svg>
              </button>
              <button aria-label="Volgend perspectief" @click="moveSlide(1)">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-6-6 6 6-6 6" /></svg>
              </button>
            </div>
          </div>
        </div>
        <div class="rec-banner-portrait">
          <img :src="bannerPerspectives[slide].image" :alt="bannerPerspectives[slide].imageAlt">
          <!-- <span class="rec-portrait-disclaimer">Illustratief perspectief · geen echte aanbeveling</span> -->
        </div>
      </section>

      <section id="perspectieven" class="rec-perspectives">
        <div class="rec-section-topline">
          <div class="rec-section-kicker">In gesprek met de zorg</div>
        </div>
        <div class="rec-section-heading">
          <h2>Andere expertise.<br />Dezelfde aandacht.</h2>
          <p>Van de behandelkamer tot de keukentafel.<br />Elk vakgebied kijkt nét even anders.</p>
        </div>
        <div class="rec-filters" role="group" aria-label="Filter op vakgebied">
          <button
            v-for="item in filters"
            :key="item"
            :class="{ active: filter === item }"
            :aria-pressed="filter === item"
            @click="filter = item"
          >
            {{ item }}<span v-if="filter === item" class="rec-filter-dot" />
          </button>
          <span class="rec-perspective-count">
            {{ visiblePerspectives.length }}
            {{ visiblePerspectives.length === 1 ? 'perspectief' : 'perspectieven' }}
          </span>
        </div>
        <div class="rec-quote-grid">
          <article
            v-for="perspective in visiblePerspectives"
            :key="perspective.field"
            class="rec-quote-card"
          >
            <div class="rec-quote-card-top">
              <span class="rec-quote-field">{{ perspective.field }}</span>
              <span class="rec-quote-mark" aria-hidden="true">“</span>
            </div>
            <blockquote>“{{ perspective.quote }}”</blockquote>
            <div class="rec-quote-person">
              <span class="rec-initials">{{ perspective.initials }}</span>
              <div>
                <h3>{{ perspective.title }}</h3>
                <span>Illustratief perspectief</span>
              </div>
            </div>
            <button
              class="rec-read-more"
              :aria-label="`Lees de toelichting bij ${perspective.title.toLowerCase()}`"
              @click="activePerspective = perspective"
            >
              Lees het perspectief
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16m-6-6 6 6-6 6" /></svg>
            </button>
          </article>
        </div>
      </section>
    </main>

    <Teleport to="body">
      <div v-if="modalOpen" class="rec-dialog-backdrop" @click.self="closeDialog">
        <section
          class="rec-dialog"
          role="dialog"
          aria-modal="true"
          aria-labelledby="rec-dialog-title"
        >
          <button ref="closeButton" class="rec-dialog-close" aria-label="Sluiten" @click="closeDialog">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 6 12 12M6 18 18 6" /></svg>
          </button>
          <div class="rec-eyebrow"><span />{{ activePerspective.field }}</div>
          <h2 id="rec-dialog-title">
            De blik van een<br />{{ activePerspective.title.toLowerCase() }}.
          </h2>
          <blockquote>“{{ activePerspective.quote }}”</blockquote>
          <p>{{ activePerspective.explanation }}</p>
          <div class="rec-dialog-note">
            <strong>Een illustratie, geen aanbeveling.</strong>
            <p>
              Deze tekst is een voorbeeld van een mogelijk perspectief. Het citaat is niet
              afkomstig van een echte zorgprofessional en vormt geen medisch advies of bewijs van
              werkzaamheid.
            </p>
          </div>
        </section>
      </div>
    </Teleport>
  </div>
</template>

<style scoped src="~/assets/css/recommendation.css"></style>
