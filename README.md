# The controlling wearable

![Greep H1 website](docs/thumbnail.png)

Dark Tech project, semester 1 2026. Greep H1 is a provocatype: a glove that bends your fingers for you, pulled
by strings from three servos in a module on your forearm. This repository holds the project documentation and the Greep
product website, a Nuxt 4 site that sells the glove the way a real brand would and tells its story with a
scroll-driven 3D model.

## Stack

| | |
|---|---|
| Framework | Nuxt 4 (`srcDir` is `app/`), generated as a static site |
| 3D | three.js, with the glove loaded as a GLB |
| Type | DM Sans via Google Fonts |
| Tests | `node --test` |

## Getting started

```bash
npm install     # postinstall runs `nuxt prepare`
npm run dev     # http://localhost:5181
```

```bash
npm run generate   # static site -> .output/public
npm test           # tests for the scroll timeline
```

## The scroll story

The first screens scroll through one sticky 3D stage. Progress through that section runs from 0 to 1 and drives
everything: the captions, the camera, the module lid and the finger.

| Progress | Caption | What the model does |
|---|---|---|
| 0 – 0.11 | Hero | Whole glove beside the headline; the finger curls once on load |
| 0.17 – 0.39 | 1. De module | Camera moves to the forearm and the lid lifts |
| 0.43 – 0.60 | 2. Het touw | View of the palm, with the string through the straw and both rings |
| 0.64 – 0.89 | 3. De beweging | The finger bends with the scroll; live joint angles and string length |
| 0.93 – 1 | Beweging met vertrouwen. | Whole glove, centred |

The caption windows are `WINDOWS` in `app/components/GloveStory.vue`; the camera, lid and finger tracks sit at the
top of `app/lib/glove.js`. The camera holds still while a caption is fully visible and moves in the gaps, so change
both together. A critically damped spring sits between the scrollbar and the story so wheel steps glide. With
reduced motion on, the camera cuts between steps instead of flying.

## The model

`public/models/greep_A_handschoen.glb` is in millimetres: x points to the fingertips, y to the back of the hand and
z to the pinky side.

- **Fingers**: the index, middle, ring and little finger bend by rotating `<finger>-finger-phalanx-proximal`,
  `-intermediate` and `-distal` about their own bending axes (`<finger>` is `index`, `middle`, `ring` or `pinky`).
- **Strings**: rebuilt on every pose. The bend string runs through the empties `touw_punt_0` to `touw_punt_3`, with
  `touw_knik_1` to `touw_knik_3` as contact points at the joints; the pull-back string over the back of the hand runs
  through `strek_punt_0` to `strek_punt_3` and over the knuckles `strek_knik_1a`/`1b` to `3a`/`3b`. Those are the
  index finger's names; the other fingers add their own after the first word: `touw_middle_punt_0`,
  `strek_pinky_knik_2a`. A finger without a `touw` mesh is left out. The readout's string length is how much shorter
  the index finger's bend string gets.
- **Lid**: `module_deksel` (and `module_led`, if there is one) lifts off.

A replacement model works as long as it keeps these node names. The current model is v2.2: box 2.1 under the forearm,
with strings to four fingers; the ring finger and the little finger share the third servo.

## Project structure

| Path | |
|---|---|
| `app/app.vue` | The page: nav, sections and footer |
| `app/components/GloveStory.vue` | Sticky 3D stage, captions and the scroll spring |
| `app/components/BuySection.vue` | Product still and the reserve button, which reserves by itself after 4 s of hesitation |
| `app/lib/glove.js` | three.js scene, finger rig and the story tracks |
| `app/lib/timeline.js` | Interpolation between track keys |
| `app/assets/css/main.css` | Design tokens and all styles |
| `public/` | Logo, favicons, glove model and its licence |
| `docs/`, `docs/sprint-1` | Standups, field testing, survey results and the sprint 1 retrospective |

## Credits

Hand model: WebXR generic-hand, © 2019 Amazon, MIT licence (`public/models/LICENSE-hand.txt`).
