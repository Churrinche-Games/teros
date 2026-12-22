import { effect } from 'payada'

// Walking in the field: everything here is dry grass, a hand on a drum, and the birds themselves.

/** Ruling a cell out: one step in dry grass. Weight, heel, toe, and the stalks it brushes past. */
const mark = effect({
  name: 'mark',
  takes: 6,
  level: -15,
  seconds: 0.45,
  send: 0.08,
  make({ take, random, layer }) {
    const side = take % 2 ? -0.18 : 0.18
    const foot = take % 2 ? -0.4 : 0.6
    const force = 1.3 * random.gauss()
    layer('thud', { at: 0, gain: -14 + force, shift: -3 + 0.6 * random.gauss(), cut: 260, seconds: 0.07, release: 0.03, pan: side })
    layer('grass-step', { at: 0.004, gain: -0.5 + force, shift: -2.5 + foot + 0.7 * random.gauss(), thin: 350, cut: 14000, seconds: 0.12, release: 0.06, pan: side })
    layer('grass-step', { at: 0.085 + 0.015 * random.next(), gain: -2.5 + force, shift: 1.5 + foot + 0.8 * random.gauss(), thin: 700, cut: 16000, seconds: 0.16, release: 0.07, pan: side })
    layer('dry-grass', { at: 0.03, gain: -11 + 2 * random.gauss(), shift: random.between(-3, 2), thin: 900, cut: 9000, attack: 0.05, seconds: 0.13, release: 0.07, pan: side * 1.8 })
  },
})

/** A nest set down: straw pressed twice, then an egg settling against another. */
const nest = effect({
  name: 'nest',
  level: -7,
  seconds: 0.7,
  send: 0.1,
  make({ layer }) {
    layer('dry-grass', { at: 0, gain: -3, thin: 400, cut: 5500, attack: 0.03, seconds: 0.16, release: 0.05, pan: -0.15 })
    layer('thud', { at: 0.06, gain: -7, shift: 1, cut: 700, seconds: 0.1, release: 0.04 })
    layer('dry-grass', { at: 0.17, gain: -9, shift: -1, thin: 500, cut: 5000, attack: 0.04, seconds: 0.14, release: 0.06, pan: 0.15 })
    layer('claves', { at: 0.2, gain: -9, shift: -10, cut: 3500, seconds: 0.05, release: 0.03 })
    layer('claves', { at: 0.27, gain: -15, shift: -8, cut: 3000, seconds: 0.04, release: 0.03, pan: 0.1 })
  },
})

/** Undo: a hand smoothing the grass back. */
const undo = effect({
  name: 'undo',
  level: -14,
  seconds: 0.4,
  send: 0.08,
  make({ layer }) {
    layer('dry-grass', { at: 0, gain: 0, shift: 3, thin: 900, cut: 11000, attack: 0.09, seconds: 0.16, release: 0.05, pan: 0.2 })
    layer('dry-grass', { at: 0.05, gain: -5, shift: -2, thin: 500, attack: 0.06, seconds: 0.14, release: 0.05, pan: -0.2 })
  },
})

/** "¡Teru, teru!": a real flock, at sunset by the river at El Manso. */
const scream = effect({
  name: 'scream',
  takes: 3,
  level: -5,
  seconds: 0.95,
  send: 0.12,
  make({ take, layer }) {
    layer('teros', { at: 0, gain: 0, pick: [3, 0, 4][take - 1], thin: 1200, attack: 0.02, seconds: 0.72, release: 0.06, pan: -0.1 })
    layer('teros', { at: 0.03, gain: -8, pick: [1, 2, 5][take - 1], shift: 1.2, thin: 1200, attack: 0.03, seconds: 0.66, release: 0.06, pan: 0.35 })
  },
})

/** Hatching: one peep for each chick, each a little higher than the last. */
const chirp = effect({
  name: 'chirp',
  takes: 10,
  level: -8,
  seconds: 0.35,
  send: 0.1,
  make({ take, random, layer }) {
    const rise = (take - 1) * 0.65 - 2
    layer('chick', { at: 0, gain: 0, pick: 1, shift: rise + 0.08 * random.gauss(), thin: 1200, pan: take % 2 ? -0.2 : 0.2 })
    layer('chick', { at: 0.09, gain: -9, pick: 3 + (take % 3), shift: rise + 0.3 * random.gauss(), thin: 1500, pan: take % 2 ? 0.3 : -0.3 })
  },
})

export default [mark, nest, undo, scream, chirp]
