import { effect } from 'payada'

/** A hint: two soft notes, a question. */
const hint = effect({
  name: 'hint',
  about: 'Asking for a hint',
  level: -7,
  seconds: 1.3,
  send: 0.4,
  make({ note }) {
    note('guitar', 69, { at: 0, gain: -2, touch: 0.3, pan: -0.1 })
    note('guitar', 76, { at: 0.13, gain: 0, touch: 0.35, pan: 0.1 })
  },
})

/** Solved: the milonga's players end together, in major. */
const win = effect({
  name: 'win',
  about: 'Solved: after the last chick',
  level: -1,
  seconds: 2.6,
  send: 0.45,
  make({ note, hit, random }) {
    const run = [57, 64, 69, 73, 76, 81]
    run.forEach((midi, i) => note('guitar', midi, { at: 0.085 * i + 0.004 * random.gauss(), gain: -4 + 0.7 * i, touch: 0.5 + 0.06 * i, pan: -0.15 }))
    hit('bombo', 'skin', { as: 'drum', at: 0, gain: -9, cut: 3000, release: 0.12, seconds: 0.4, pan: -0.2 })
    for (const [i, midi] of [69, 73, 76].entries()) note('accordion', midi, { at: 0.46 + 0.015 * i, gain: -11, cut: 4500, attack: 0.05, swell: 0.4, seconds: 0.95, release: 0.09, pan: 0.25 })
    note('bass', 33, { at: 0.44, gain: -4, cut: 4500, seconds: 1.2, release: 0.15 })
    hit('bombo', 'skin', { as: 'drum', at: 0.44, gain: -6, cut: 4000, release: 0.12, seconds: 0.45, pan: -0.2 })
  },
})

export default [hint, win]
