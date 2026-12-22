import { milonga, song } from 'payada'

// A slow milonga campera in A minor, 24 bars in two halves. First the accordion sings and the guitar
// answers in its rests; then the guitar takes the tune and the band steps back, until the accordion
// breathes in again and leads into the loop.

const Am = [45, 52, 57, 60, 64]
const Dm = [50, 57, 62, 65, 69]
const E7 = [40, 52, 56, 62, 64]
const CHORDS = [Am, Am, E7, E7, E7, E7, Am, Am, Dm, Am, E7, Am]
const ROOTS = [33, 33, 28, 28, 28, 28, 33, 33, 38, 33, 28, 33]
const FIFTHS = [40, 40, 35, 35, 35, 35, 40, 40, 33, 40, 35, 40]
const HALF = CHORDS.length

type Tune = [bar: number, pulse: number, midi: number][]
const TUNE: Tune = [
  [1, 0, 72], [1, 3, 71], [1, 6, 69], [3, 0, 68], [3, 3, 71], [3, 6, 74], [5, 0, 74], [5, 3, 72], [5, 6, 71], [7, 0, 72], [7, 3, 69],
  [8, 0, 77], [8, 3, 76], [8, 6, 74], [9, 0, 76], [9, 3, 72], [10, 0, 71], [10, 3, 68], [10, 6, 71], [11, 0, 69],
]
/** What the guitar plays while the accordion rests. */
const ANSWERS: Tune = [
  [0, 4, 69], [0, 5, 71], [0, 6, 72], [0, 7, 76], [2, 3, 76], [2, 4, 74], [2, 5, 71], [2, 6, 68], [4, 2, 64], [4, 3, 68], [4, 4, 71], [4, 6, 76],
  [6, 3, 69], [6, 4, 72], [6, 5, 76], [6, 6, 81], [7, 6, 76], [11, 3, 72], [11, 4, 76], [11, 6, 69],
]
/** The second voice under a note of the tune. */
const UNDER: Record<number, number> = { 77: 74, 76: 72, 74: 71, 72: 69, 71: 68, 69: 64, 68: 64 }
/** The note above, for a grace note. */
const above = (midi: number) => midi + ([71, 72, 76].includes(midi) ? 1 : 2)
const TUNE_STRING = 6

export default song({
  name: 'milonga',
  about: 'While playing',
  pulse: 0.19,
  pulses: milonga.pulses,
  bars: 2 * HALF,
  instruments: {
    guitar: { use: 'guitar', level: -3 },
    accordion: { use: 'accordion', level: -7.6 },
    bass: { use: 'bass', level: -5.2 },
    drum: { use: 'bombo', level: -3.4 },
    rim: { use: 'bombo', level: -1, tune: 0, pan: -0.35, ring: 0.3, bright: [9000, 9000] },
  },
  play({ guitar, accordion, bass, drum, rim, random }) {
    for (let bar = 0; bar < 2 * HALF; bar++) {
      const b = bar % HALF
      const accordionLeads = bar < HALF
      const back = bar >= 20
      const fill = b === HALF - 1
      const tune = TUNE.filter(([at]) => at === b)
      const answer = accordionLeads ? ANSWERS.filter(([at]) => at === b) : []

      for (const [pulse, voice, touch] of milonga.guitar) {
        // One hand can't pick the chord and answer at once.
        if (voice > 1 && answer.some(([, at]) => at === pulse)) continue
        guitar.note({ bar, pulse, string: voice, midi: CHORDS[b][voice], touch: touch * (accordionLeads ? 0.82 : 1), nudge: voice > 1 ? 0.007 : 0 })
      }
      for (const [, pulse, midi] of answer) guitar.note({ bar, pulse, midi, string: TUNE_STRING, touch: 0.56 })

      tune.forEach(([, pulse, midi], i) => {
        const length = (tune[i + 1]?.[1] ?? (fill ? 7 : 8)) - pulse
        if (accordionLeads) {
          accordion.note({ bar, pulse, midi, touch: 0.62, length: length * 0.96, nudge: 0.008 })
          if (pulse === 0) accordion.note({ bar, pulse, midi: UNDER[midi], touch: 0.34, length: length * 0.96, nudge: 0.018 })
          if (pulse === 3 && b !== 10) accordion.note({ bar, pulse, midi: above(midi), touch: 0.38, length: 0.35, nudge: -0.062 })
        } else {
          guitar.note({ bar, pulse, midi, string: TUNE_STRING, touch: 0.7, nudge: 0.008 })
          if (pulse === 0) guitar.note({ bar, pulse, midi: UNDER[midi], string: TUNE_STRING - 1, touch: 0.42, nudge: -0.006 })
        }
      })
      if (back) {
        // The accordion breathes in, a little more each bar.
        const touch = 0.2 + 0.04 * (bar - 20)
        for (const [i, voice] of [2, 3].entries()) {
          const midi = CHORDS[b][voice] + 12
          accordion.note({ bar, pulse: 0, midi: midi > 76 ? midi - 12 : midi, touch, length: 7.6, nudge: 0.02 * i })
        }
      }

      const [root, fifth, next] = [ROOTS[b], FIFTHS[b], ROOTS[(b + 1) % HALF]]
      const walk = next === root ? fifth : next + (next > root ? -2 : 2)
      const line = accordionLeads ? [[0, root, 0.95, 3], [3, fifth, 0.68, 3], [6, walk, 0.8, 2]] : bar % 2 ? [[0, root, 0.68, 6]] : [[0, root, 0.72, 6], [6, fifth, 0.5, 2]]
      for (const [pulse, midi, touch, length] of line) bass.note({ bar, pulse, midi, touch, length: length * 0.95, string: 0 })

      const skins = !accordionLeads && !back ? [[0, 0.5]] : fill ? [[0, 0.9], [3, 0.65], [5, 0.56], [6, 0.78], [7, 0.85]] : [[0, 1], [3, 0.6], [6, 0.78]]
      for (const [pulse, touch] of skins) drum.hit({ bar, pulse, hit: 'skin', touch })
      for (const [pulse, touch] of [[1, 0.24], [2, 0.36], [4, 0.27], [5, 0.43], [7, 0.31]]) {
        if ((fill && pulse > 4) || random.next() > (accordionLeads ? 0.92 : 0.6)) continue
        rim.hit({ bar, pulse, hit: 'rim', touch: touch * (accordionLeads ? 1 : 0.68) })
      }
    }
  },
})
