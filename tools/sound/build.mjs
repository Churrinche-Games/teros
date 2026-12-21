// Writes Teros' sound effects and music into src/sound (committed; Godot imports them).
//   node tools/sound/build.mjs
// Field sounds: a footstep in dry grass, a nest settling, the tero's two-note scream, chicks that
// chirp a step higher each. The music is a slow milonga campera on one guitar.
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { RATE, tone, noise, pluck, envelope, mix, loopFold, normalize, wav } from "../../addons/churrinche_kit/sound/synth.mjs";

const out = join(dirname(fileURLToPath(import.meta.url)), "../../src/sound");
mkdirSync(out, { recursive: true });
const hz = (midi) => 440 * Math.pow(2, (midi - 69) / 12);
const finish = (s, peak, release = 0.03) => normalize(envelope(s, { attack: 0.002, release }), peak);

/** Noise with a crude low-pass (a running average), for grass and straw. */
function soft(dur, seed, gain, width) {
  const s = noise({ dur, seed, gain }), o = new Float32Array(s.length);
  let acc = 0;
  for (let i = 0; i < s.length; i++) {
    acc += s[i] - (i >= width ? s[i - width] : 0);
    o[i] = acc / width;
  }
  return o;
}
const rustle = (dur, seed, width) => envelope(soft(dur, seed, 1, width), { attack: dur * 0.3, release: dur * 0.6 });

/** One note of the scream: a harsh call that jumps up and falls, with a rasp. */
function call(f, dur, seed) {
  return envelope(mix(dur, [
    [tone({ freq: f * 0.8, freqEnd: f * 1.25, dur: dur * 0.3, wave: "triangle", gain: 0.6 }), 0],
    [tone({ freq: f * 1.25, freqEnd: f * 0.7, dur: dur * 0.7, wave: "triangle", gain: 0.6 }), dur * 0.3],
    [tone({ freq: f * 2.5, freqEnd: f * 1.4, dur: dur * 0.7, wave: "square", gain: 0.08 }), dur * 0.3],
    [soft(dur, seed, 0.25, 2), 0],
  ]), { attack: 0.01, release: dur * 0.35 });
}
/** "¡Teru, teru!" */
const scream = (f, seed) => mix(0.72, [
  [call(f, 0.13, seed), 0], [call(f * 1.12, 0.17, seed + 1), 0.14],
  [call(f, 0.13, seed + 2), 0.36], [call(f * 1.12, 0.19, seed + 3), 0.5],
]);

const chirp = (k) => {
  const f = 2100 * Math.pow(2, (k - 1) / 14);
  return mix(0.2, [
    [envelope(tone({ freq: f, freqEnd: f * 1.35, dur: 0.06, gain: 0.6 }), { attack: 0.005, release: 0.03 }), 0],
    [envelope(tone({ freq: f * 1.1, freqEnd: f * 1.5, dur: 0.07, gain: 0.6 }), { attack: 0.005, release: 0.04 }), 0.08],
  ]);
};
/** Guitar notes, [midi, seconds from the start], ringing for `dur`. */
const notes = (dur, list, ring = 0.7) => mix(dur, list.map(([m, at], i) => [pluck({ freq: hz(m), dur: ring, seed: 300 + i + m, damping: 0.996 }), at]));

const effects = {
  mark: finish(mix(0.09, [[rustle(0.08, 1, 5), 0]]), 0.22, 0.03),
  nest: finish(mix(0.35, [
    [rustle(0.18, 2, 8), 0],
    [envelope(tone({ freq: 210, freqEnd: 150, dur: 0.16, gain: 0.5 }), { release: 0.12 }), 0.08],
    [pluck({ freq: hz(64), dur: 0.25, seed: 9, gain: 0.35, damping: 0.99 }), 0.08],
  ]), 0.42, 0.08),
  undo: finish(mix(0.2, [[rustle(0.1, 3, 6), 0], [envelope(tone({ freq: 320, freqEnd: 210, dur: 0.12, gain: 0.4 }), { release: 0.08 }), 0.03]]), 0.28, 0.05),
  hint: finish(notes(0.8, [[69, 0], [76, 0.11]], 0.65), 0.42, 0.2),
  scream_1: finish(scream(1500, 20), 0.34, 0.08),
  scream_2: finish(scream(1620, 30), 0.34, 0.08),
  scream_3: finish(scream(1410, 40), 0.34, 0.08),
  win: finish(notes(1.45, [[57, 0], [64, 0.1], [69, 0.2], [73, 0.3], [76, 0.4], [81, 0.55]], 0.9), 0.6, 0.3),
};
for (let k = 1; k <= 10; k++) effects[`chirp_${k}`] = finish(chirp(k), 0.3, 0.03);

// Music: twelve bars of milonga in A minor. Each bar has eight pulses accented 3-3-2, with the
// thumb on the accents and the fingers between.
const Am = [45, 52, 57, 60, 64], Dm = [50, 57, 62, 65, 69], E7 = [40, 52, 56, 62, 64];
const BARS = [Am, Am, E7, E7, E7, E7, Am, Am, Dm, Am, E7, Am];
const PULSE = 0.19, BAR = 8 * PULSE, LOOP = BARS.length * BAR;
// Which string of the chord each pulse plays, and how hard.
const PICK = [[0, 0.55], [2, 0.22], [3, 0.24], [1, 0.45], [3, 0.22], [4, 0.26], [1, 0.4], [3, 0.24]];
// A sparse melody: [bar, pulse, midi].
const TUNE = [[1, 0, 72], [1, 3, 71], [1, 6, 69], [3, 0, 68], [3, 3, 71], [3, 6, 74], [5, 0, 74], [5, 3, 72], [5, 6, 71],
  [7, 0, 72], [7, 3, 69], [8, 0, 77], [8, 3, 76], [8, 6, 74], [9, 0, 76], [9, 3, 72], [10, 0, 71], [10, 3, 68], [10, 6, 71], [11, 0, 69]];
const parts = [];
BARS.forEach((chord, bar) => PICK.forEach(([string, gain], k) => {
  // The fingers lag a hair behind the thumb, never twice the same.
  const late = string > 1 ? 0.006 + ((bar * 5 + k * 3) % 4) * 0.003 : 0;
  parts.push([pluck({ freq: hz(chord[string]), dur: 0.9, seed: 500 + bar * 8 + k, gain, damping: 0.9965 }), bar * BAR + k * PULSE + late]);
}));
for (const [bar, k, m] of TUNE) parts.push([pluck({ freq: hz(m), dur: 1.1, seed: 900 + bar * 8 + k, gain: 0.36, damping: 0.998 }), bar * BAR + k * PULSE]);
const music = normalize(loopFold(mix(LOOP + 1.2, parts), Math.round(LOOP * RATE)), 0.42);

for (const [name, s] of Object.entries({ ...effects, music })) writeFileSync(join(out, `${name}.wav`), wav(s));
console.log(`wrote ${Object.keys(effects).length + 1} sounds to src/sound`);
