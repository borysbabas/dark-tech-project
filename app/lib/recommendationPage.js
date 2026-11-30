import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'

const perspectives = [
  {
    field: 'Revalidatie',
    title: 'Revalidatiearts',
    quote:
      'De belangrijkste vraag is niet wat de techniek kan. Maar wat iemand er in het dagelijks leven mee kan doen.',
    explanation:
      'Een perspectief op zelfstandigheid, persoonlijke doelen en de plek van een hulpmiddel in het dagelijks leven.',
    initials: 'RA',
    image: '/AiPfpRevalidatie.webp',
    imageAlt: 'Illustratief AI-portret van een revalidatiearts',
  },
  {
    field: 'Handtherapie',
    title: 'Handtherapeut',
    quote:
      'Een hulpmiddel moet aansluiten bij de hand, de beweging én de persoon die het gebruikt.',
    explanation:
      'Een perspectief op draagcomfort, bewegingsvrijheid en ondersteuning die past bij de gebruiker.',
    initials: 'HT',
    image: '/AiPfpHandtherapie.webp',
    imageAlt: 'Illustratief AI-portret van een handtherapeut',
  },
  {
    field: 'Ergotherapie',
    title: 'Ergotherapeut',
    quote:
      'Juist de kleine, alledaagse handelingen zijn een goed vertrekpunt voor het ontwerpen van ondersteuning.',
    explanation:
      'Een perspectief op dagelijkse routines, gebruiksgemak en wat voor iemand persoonlijk belangrijk is.',
    initials: 'ET',
    image: '/AiPfpErgotherapie.webp',
    imageAlt: 'Illustratief AI-portret van een ergotherapeut',
  },
  {
    field: 'Handtherapie',
    title: 'Handtherapeut',
    quote:
      'De hulpmiddel helpt de hand op alle vlakken, van rust tot actie.',
    explanation:
      'Een perspectief op draagcomfort, bewegingsvrijheid en ondersteuning die past bij de gebruiker.',
    initials: 'AZ',
    image: '/AiPfpHandtherapie.webp',
    imageAlt: 'Illustratief AI-portret van een handtherapeut',
  },
]

const bannerPerspectives = computed(() => perspectives.slice(0, 3))

const filters = ['Alle perspectieven', 'Revalidatie', 'Handtherapie', 'Ergotherapie']
const SLIDE_INTERVAL_MS = 10_000

export function useRecommendationPage() {
  const filter = ref(filters[0])
  const slide = ref(0)
  const activePerspective = ref(null)
  const hovered = ref(false)
  const focused = ref(false)
  const hidden = ref(false)
  const reducedMotion = ref(false)
  const closeButton = ref(null)

  const visiblePerspectives = computed(() =>
    perspectives.filter((item) => filter.value === filters[0] || item.field === filter.value),
  )
  const modalOpen = computed(() => Boolean(activePerspective.value))
  const autoplayPaused = computed(
    () =>
      hovered.value ||
      focused.value ||
      hidden.value ||
      reducedMotion.value ||
      modalOpen.value,
  )

  function moveSlide(direction) {
    const count = bannerPerspectives.value.length
    if (!count) return
    slide.value = (slide.value + direction + count) % count
  }

  function closeDialog() {
    activePerspective.value = null
  }

  function onVisibilityChange() {
    hidden.value = document.hidden
  }

  function onBannerFocusOut(event) {
    if (!event.currentTarget.contains(event.relatedTarget)) focused.value = false
  }

  function onKeydown(event) {
    if (!modalOpen.value) return

    if (event.key === 'Escape') {
      closeDialog()
      return
    }

    if (event.key !== 'Tab') return
    const controls = Array.from(
      document.querySelectorAll('.rec-dialog button, .rec-dialog a'),
    ).filter((element) => !element.hasAttribute('disabled'))
    const first = controls[0]
    const last = controls[controls.length - 1]

    if (event.shiftKey && document.activeElement === first) {
      event.preventDefault()
      last?.focus()
    } else if (!event.shiftKey && document.activeElement === last) {
      event.preventDefault()
      first?.focus()
    }
  }

  let motionQuery
  let previousFocus = null
  let previousOverflow = ''

  onMounted(() => {
    hidden.value = document.hidden
    motionQuery = window.matchMedia('(prefers-reduced-motion: reduce)')
    reducedMotion.value = motionQuery.matches
    motionQuery.addEventListener('change', onMotionPreferenceChange)
    document.addEventListener('visibilitychange', onVisibilityChange)
  })

  onUnmounted(() => {
    motionQuery?.removeEventListener('change', onMotionPreferenceChange)
    document.removeEventListener('visibilitychange', onVisibilityChange)
    document.removeEventListener('keydown', onKeydown)
    if (modalOpen.value) document.body.style.overflow = previousOverflow
  })

  function onMotionPreferenceChange(event) {
    reducedMotion.value = event.matches
  }

  watch([slide, autoplayPaused], ([, paused], _previous, onCleanup) => {
    if (paused) return
    const timeout = window.setTimeout(moveSlide.bind(null, 1), SLIDE_INTERVAL_MS)
    onCleanup(() => window.clearTimeout(timeout))
  }, { immediate: import.meta.client })

  watch(modalOpen, async (isOpen) => {
    if (isOpen) {
      previousFocus = document.activeElement
      previousOverflow = document.body.style.overflow
      document.body.style.overflow = 'hidden'
      document.addEventListener('keydown', onKeydown)
      await nextTick()
      closeButton.value?.focus()
      return
    }

    document.body.style.overflow = previousOverflow
    document.removeEventListener('keydown', onKeydown)
    previousFocus?.focus?.()
    previousFocus = null
  })

  return {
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
  }
}